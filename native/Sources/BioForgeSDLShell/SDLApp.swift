// The start of the SDL shell: SDL, the per-user folders, the settings file, then the loop. BioForgeSDL's main.swift only calls `run`.
//   BIOFORGE_HD_SMOKE=<n>   (Windows) builds n textures of High-Resolution Art into a temporary folder with the real upscaler, prints
//                           "hd smoke: provider DirectML frames <n>" and exits (0, or 1 when it couldn't); needs BIOFORGE_DATA
import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation

public enum SDLApp {
    @MainActor
    public static func run() -> Int32 {
        let env = ProcessInfo.processInfo.environment
        var upscaler: (@Sendable () throws -> any Upscaler)?
        #if os(Windows)
        // HDCube.onnx, onnxruntime.dll and DirectML.dll next to the program (or BIOFORGE_HD_MODEL / BIOFORGE_ORT_DIR): High-Resolution Art.
        let program = SDL_GetBasePath().map { URL(fileURLWithPath: String(cString: $0), isDirectory: true) }
        if let files = OnnxUpscaler.locate(environment: env, programFolder: program) { upscaler = { try OnnxUpscaler(files: files) } }
        if let n = env["BIOFORGE_HD_SMOKE"].flatMap({ Int($0) }) { return hdSmoke(textures: n, files: OnnxUpscaler.locate(environment: env, programFolder: program), data: env["BIOFORGE_DATA"]) }
        #endif
        SDL_SetAppMetadata("BioForge", "dev", "BioForge")
        guard SDL_Init(BF_INIT_SHELL) else {
            FileHandle.standardError.write(Data("SDL_Init failed: \(String(cString: SDL_GetError()))\n".utf8))
            return 1
        }
        defer { SDL_Quit() }
        #if os(Windows)
        let paths = HostPaths.windows() ?? HostPaths.linux()
        #elseif os(macOS)
        // Development only: the Mac app has its own shell and its own files, which this must never touch.
        let paths = HostPaths.linux(env: [:], home: FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/BioForge-SDL", isDirectory: true))
        #else
        let paths = HostPaths.linux()
        #endif
        let log = SDLLog()
        let shell = SDLShell(paths: paths, store: FileSettingsStore(file: paths.settingsFile, log: log), environment: env, log: log, upscaler: upscaler)
        shell.start()
        return shell.run()
    }

    #if os(Windows)
    /// BIOFORGE_HD_SMOKE: the packaged runtime and model, on the graphics card, building a few textures as a player's first build would.
    static func hdSmoke(textures n: Int, files: OnnxUpscaler.Files?, data: String?) -> Int32 {
        func fail(_ text: String) -> Int32 { FileHandle.standardError.write(Data("hd smoke: \(text)\n".utf8)); return 1 }
        guard let files else { return fail("no HDCube.onnx or onnxruntime.dll next to the program") }
        guard let data, !data.isEmpty else { return fail("BIOFORGE_DATA is not set") }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("bioforge-hd-smoke-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        do {
            let up = try OnnxUpscaler(files: files)
            try PixelPackBuilder(game: GameFolder(URL(fileURLWithPath: data, isDirectory: true)), root: root, factor: 2, upscaler: up, rooms: [], monitors: [], textureLimit: n)
                .run(isCancelled: { false }, progress: { _ in }, roomDone: { _ in })
            let frames = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.compactMap { ($0 as? URL)?.pathExtension == "frm" ? 1 : nil }.count ?? 0
            print("hd smoke: provider \(up.provider.rawValue) frames \(frames)")
            return frames == n ? 0 : 1
        } catch { return fail("\(error)") }
    }
    #endif
}
