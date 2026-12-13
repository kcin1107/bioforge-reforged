// The High-Resolution Art guide on Windows: HDcube through ONNX Runtime, on DirectML and on the CPU. Needs the model and the runtime:
// BIOFORGE_HD_MODEL (HDCube.onnx from re/tools/convert_onnx.py) and BIOFORGE_ORT_DIR (a folder with onnxruntime.dll 1.24.4 and
// DirectML.dll), as package-windows.ps1 stages them. BIOFORGE_HD_BUILD=2 or 4 also builds a whole pack and prints how long it took.
import BioForgeCore
import Foundation
import Testing
import WinSDK
@testable import BioForgeSDLShell

private let env = ProcessInfo.processInfo.environment
private let hdFiles = OnnxUpscaler.locate(environment: env, programFolder: nil)

/// A picture with edges and gradients, so the model has something to do.
private func testPicture(width w: Int, height h: Int) -> [UInt8] {
    (0..<(w * h)).flatMap { i -> [UInt8] in
        let x = i % w, y = i / w
        return [UInt8((x * 255) / max(1, w - 1)), UInt8((y * 255) / max(1, h - 1)), (x / 6 + y / 6) % 2 == 0 ? 40 : 220]
    }
}

@Suite(.enabled(if: hdFiles != nil, "set BIOFORGE_HD_MODEL and BIOFORGE_ORT_DIR (HDCube.onnx, onnxruntime.dll, DirectML.dll)"), .serialized)
struct OnnxUpscalerTests {
    @Test func theRuntimeAndDirectMLComeFromTheGivenFolder() throws {
        let files = try #require(hdFiles)
        _ = try OnnxUpscaler(files: files, provider: .directML)
        for name in ["onnxruntime.dll", "DirectML.dll"] {
            let module = try #require(name.withCString(encodedAs: UTF16.self) { GetModuleHandleW($0) }, "\(name) isn't loaded")
            #expect(OnnxUpscaler.modulePath(module).caseInsensitiveCompare(files.runtime.appendingPathComponent(name).displayPath) == .orderedSame)
        }
    }

    @Test func aFourTimesPictureInRangeForAnySize() throws {
        let up = try OnnxUpscaler(files: try #require(hdFiles), provider: .directML)
        for (w, h) in [(32, 32), (45, 37), (320, 200)] {
            let out = try up.upscale(testPicture(width: w, height: h), width: w, height: h)
            #expect(out.count == 16 * w * h * 3)
            #expect(out.allSatisfy { $0 >= 0 && $0 <= 255 })
        }
    }

    /// The CPU path alone, for a PC (or a CI runner) without a DirectX 12 graphics card: the runtime from the given folder, 4x pictures in range.
    @Test func aFourTimesPictureOnTheCPU() throws {
        let files = try #require(hdFiles)
        let up = try OnnxUpscaler(files: files, provider: .cpu)
        let module = try #require("onnxruntime.dll".withCString(encodedAs: UTF16.self) { GetModuleHandleW($0) }, "onnxruntime.dll isn't loaded")
        #expect(OnnxUpscaler.modulePath(module).caseInsensitiveCompare(files.runtime.appendingPathComponent("onnxruntime.dll").displayPath) == .orderedSame)
        for (w, h) in [(32, 32), (45, 37)] {
            let out = try up.upscale(testPicture(width: w, height: h), width: w, height: h)
            #expect(out.count == 16 * w * h * 3)
            #expect(out.allSatisfy { $0 >= 0 && $0 <= 255 })
        }
    }

    /// The graphics card and the CPU give nearly the same picture (the pack is palette indices chosen from it, so tiny differences rarely matter).
    @Test func directMLMatchesTheCPU() throws {
        let files = try #require(hdFiles)
        let gpu = try OnnxUpscaler(files: files, provider: .directML), cpu = try OnnxUpscaler(files: files, provider: .cpu)
        let w = 64, h = 48, rgb = testPicture(width: w, height: h)
        let a = try gpu.upscale(rgb, width: w, height: h), b = try cpu.upscale(rgb, width: w, height: h)
        let worst = zip(a, b).map { abs($0 - $1) }.max() ?? 0
        print("DirectML vs CPU, \(w)x\(h): largest difference \(worst) of 255")
        #expect(worst < 2)
    }

    @Test func aFolderWithoutTheRuntimeIsNotFound() throws {
        let empty = FileManager.default.temporaryDirectory.appendingPathComponent("no-ort-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: empty, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: empty) }
        let model = try #require(hdFiles).model
        #expect(OnnxUpscaler.locate(environment: ["BIOFORGE_HD_MODEL": model.path, "BIOFORGE_ORT_DIR": empty.path], programFolder: nil) == nil)
        #expect(OnnxUpscaler.locate(environment: [:], programFolder: empty) == nil)
        #expect(throws: FormatError.self) { try OnnxUpscaler(files: .init(model: model, runtime: empty), provider: .cpu) }
    }

    /// Opt-in: the whole pack at BIOFORGE_HD_BUILD (2 or 4) on DirectML, as a player's first build; prints the time and the memory.
    @Test(.enabled(if: env["BIOFORGE_HD_BUILD"] != nil && env["BIOFORGE_DATA"] != nil, "set BIOFORGE_HD_BUILD=2 or 4 and BIOFORGE_DATA"))
    func aWholePackOnDirectML() throws {
        let factor = Int(env["BIOFORGE_HD_BUILD"] ?? "") ?? 4
        let game = GameFolder(URL(fileURLWithPath: try #require(env["BIOFORGE_DATA"]), isDirectory: true))
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("hd-build-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let up = try OnnxUpscaler(files: try #require(hdFiles), provider: .directML)
        let start = Date()
        var lastPercent = -1
        try PixelPackBuilder(game: game, root: root, factor: factor, upscaler: up).run(isCancelled: { false }, progress: { p in
            let percent = Int(p * 100)
            if percent / 10 != lastPercent / 10 { print("\(percent)% after \(Int(Date().timeIntervalSince(start))) s"); lastPercent = percent }
        }, roomDone: { _ in }, monitorDone: { _ in })
        let minutes = Date().timeIntervalSince(start) / 60
        let frames = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.compactMap { ($0 as? URL)?.pathExtension == "frm" ? 1 : nil }.count ?? 0
        var counters = PROCESS_MEMORY_COUNTERS_EX()
        let size = DWORD(MemoryLayout<PROCESS_MEMORY_COUNTERS_EX>.size)
        counters.cb = size
        _ = withUnsafeMutablePointer(to: &counters) { $0.withMemoryRebound(to: PROCESS_MEMORY_COUNTERS.self, capacity: 1) { K32GetProcessMemoryInfo(GetCurrentProcess(), $0, size) } }
        print("\(factor)x pack: \(frames) frames in \(String(format: "%.1f", minutes)) min; private \(counters.PrivateUsage / 1_048_576) MB, peak working set \(counters.PeakWorkingSetSize / 1_048_576) MB")
        #expect(PixelPackBuilder.isComplete(root: root))
        #expect(frames > 1000)
    }
}
