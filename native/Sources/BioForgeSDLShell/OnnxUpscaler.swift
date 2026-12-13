// The guide for High-Resolution Art on Windows: HDcube (4xHDcubeDigital-A, converted by re/tools/convert_onnx.py) run by ONNX Runtime on the
// graphics card through DirectML, as CoreMLUpscaler runs it on the Mac's Neural Engine. onnxruntime.dll and DirectML.dll are loaded at run
// time by full path from the program's folder: Windows' System32 has older copies of both, and without them the game still runs, only
// without the art. Every DX12 graphics card works (NVIDIA, AMD, Intel), on Windows 10 1903 and later.
#if os(Windows)
import BioForgeCore
import COnnxRuntime
import Foundation
import WinSDK

final class OnnxUpscaler: Upscaler, @unchecked Sendable {
    enum Provider: String, Sendable { case directML = "DirectML", cpu = "CPU" }

    /// The model and the folder with onnxruntime.dll and DirectML.dll.
    struct Files: Sendable, Equatable { let model: URL, runtime: URL }

    static let runtimeVersion = "1.24.4"
    static let modelName = "HDCube.onnx"

    /// BIOFORGE_HD_MODEL and BIOFORGE_ORT_DIR (development), else next to the program; nil when either is missing.
    static func locate(environment: [String: String], programFolder: URL?) -> Files? {
        func path(_ key: String) -> URL? { environment[key].flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0) } }
        guard let model = path("BIOFORGE_HD_MODEL") ?? programFolder?.appendingPathComponent(modelName),
              let runtime = path("BIOFORGE_ORT_DIR") ?? programFolder else { return nil }
        let fm = FileManager.default
        guard fm.fileExists(atPath: model.path), fm.fileExists(atPath: runtime.appendingPathComponent("onnxruntime.dll").path) else { return nil }
        return Files(model: model, runtime: runtime)
    }

    let provider: Provider
    private let api: UnsafePointer<OrtApi>
    private let session: OpaquePointer
    private let memory: OpaquePointer
    private let lock = NSLock()          // one Run at a time (DirectML wants it; the builder calls from one thread anyway)

    /// Loads the runtime and the model; DirectML on the first graphics card unless `provider` is .cpu (the tests compare both).
    init(files: Files, provider: Provider = .directML) throws {
        if provider == .directML { _ = try Self.load("DirectML.dll", from: files.runtime) }      // loaded first, so onnxruntime.dll takes this one
        let ort = try Self.load("onnxruntime.dll", from: files.runtime)
        guard let entry = GetProcAddress(ort, "OrtGetApiBase") else { throw FormatError("onnxruntime.dll has no OrtGetApiBase") }
        typealias GetApiBase = @convention(c) () -> UnsafePointer<OrtApiBase>?
        guard let base = unsafeBitCast(entry, to: GetApiBase.self)() else { throw FormatError("onnxruntime.dll gave no API") }
        let version = base.pointee.GetVersionString?().map { String(cString: $0) } ?? "?"
        guard version == Self.runtimeVersion, let api = base.pointee.GetApi?(UInt32(ORT_API_VERSION)) else {
            throw FormatError("onnxruntime.dll is version \(version), not \(Self.runtimeVersion)")
        }
        self.api = api
        self.provider = provider
        let a = api.pointee
        func check(_ status: OpaquePointer?) throws {
            guard let status else { return }
            defer { a.ReleaseStatus!(status) }
            throw FormatError("ONNX Runtime: \(a.GetErrorMessage!(status).map { String(cString: $0) } ?? "unknown error")")
        }
        var env: OpaquePointer?
        try check(a.CreateEnv!(ORT_LOGGING_LEVEL_WARNING, "BioForge", &env))
        var options: OpaquePointer?
        try check(a.CreateSessionOptions!(&options))
        defer { a.ReleaseSessionOptions!(options) }
        try check(a.DisableMemPattern!(options))                       // as the DirectML provider requires
        try check(a.SetSessionExecutionMode!(options, ORT_SEQUENTIAL))
        if provider == .directML {
            guard let append = GetProcAddress(ort, "OrtSessionOptionsAppendExecutionProvider_DML") else { throw FormatError("onnxruntime.dll has no DirectML") }
            typealias AppendDML = @convention(c) (OpaquePointer?, Int32) -> OpaquePointer?
            try check(unsafeBitCast(append, to: AppendDML.self)(options, 0))
        }
        var session: OpaquePointer?
        try files.model.displayPath.withCString(encodedAs: UTF16.self) { try check(a.CreateSession!(env, $0, options, &session)) }
        var memory: OpaquePointer?
        try check(a.CreateCpuMemoryInfo!(OrtArenaAllocator, OrtMemTypeDefault, &memory))
        guard let session, let memory else { throw FormatError("ONNX Runtime made no session") }
        self.session = session
        self.memory = memory
        // The env, the session and the DLLs live as long as the program: releasing a session or unloading the DLL while DirectML's threads
        // wind down has crashed other programs, and there is one upscaler per build.
    }

    /// The DLL in `folder` by full path (its own dependencies from that folder, then System32), and nothing else of that name.
    private static func load(_ name: String, from folder: URL) throws -> HMODULE {
        let file = folder.appendingPathComponent(name).displayPath
        guard let module = file.withCString(encodedAs: UTF16.self, { LoadLibraryExW($0, nil, DWORD(LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_SYSTEM32)) }) else {
            throw FormatError("\(file) couldn’t be loaded (error \(GetLastError()))")
        }
        let loaded = modulePath(module)
        guard loaded.caseInsensitiveCompare(file) == .orderedSame else { throw FormatError("\(name) came from \(loaded), not \(file)") }
        return module
    }

    /// Where a loaded module's file is.
    static func modulePath(_ module: HMODULE) -> String {
        var buffer = [WCHAR](repeating: 0, count: 32_768)
        let n = GetModuleFileNameW(module, &buffer, DWORD(buffer.count))
        return String(decoding: buffer[..<Int(n)], as: UTF16.self)
    }

    func upscale(_ rgb: [UInt8], width w: Int, height h: Int) throws -> [Float] {
        let a = api.pointee
        func check(_ status: OpaquePointer?) throws {
            guard let status else { return }
            defer { a.ReleaseStatus!(status) }
            throw FormatError("ONNX Runtime: \(a.GetErrorMessage!(status).map { String(cString: $0) } ?? "unknown error")")
        }
        var input = [Float](repeating: 0, count: 3 * w * h)                // 1x3xHxW, RGB in 0..1
        for i in 0..<(w * h) { for c in 0..<3 { input[c * w * h + i] = Float(rgb[3 * i + c]) / 255 } }
        var shape: [Int64] = [1, 3, Int64(h), Int64(w)]
        lock.lock(); defer { lock.unlock() }
        var inValue: OpaquePointer?, outValue: OpaquePointer?
        defer { a.ReleaseValue!(inValue); a.ReleaseValue!(outValue) }
        try input.withUnsafeMutableBytes { bytes in
            try check(a.CreateTensorWithDataAsOrtValue!(memory, bytes.baseAddress, bytes.count, &shape, 4, ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, &inValue))
            try withExtendedLifetime(inValue) {
                var inputs: [OpaquePointer?] = [inValue]
                try "image".withCString { inName in
                    try "upscaled".withCString { outName in
                        var inNames: [UnsafePointer<CChar>?] = [inName], outNames: [UnsafePointer<CChar>?] = [outName]
                        try check(a.Run!(session, nil, &inNames, &inputs, 1, &outNames, 1, &outValue))
                    }
                }
            }
        }
        var info: OpaquePointer?
        try check(a.GetTensorTypeAndShape!(outValue, &info))
        defer { a.ReleaseTensorTypeAndShapeInfo!(info) }
        var count = 0
        try check(a.GetDimensionsCount!(info, &count))
        var dims = [Int64](repeating: 0, count: count)
        try check(a.GetDimensions!(info, &dims, count))
        guard dims == [1, 3, Int64(4 * h), Int64(4 * w)] else { throw FormatError("the model gave \(dims) for \(w)x\(h), not 4x") }
        var data: UnsafeMutableRawPointer?
        try check(a.GetTensorMutableData!(outValue, &data))
        guard let out = data?.assumingMemoryBound(to: Float.self) else { throw FormatError("ONNX Runtime gave no picture") }
        let W = 4 * w, plane = W * 4 * h                                    // 1x3x4Hx4W out, 4Hx4Wx3 in 0...255 back (as CoreMLUpscaler)
        var result = [Float](repeating: 0, count: 3 * plane)
        for i in 0..<plane { for c in 0..<3 { result[3 * i + c] = min(max(out[c * plane + i], 0), 1) * 255 } }
        return result
    }
}
#endif
