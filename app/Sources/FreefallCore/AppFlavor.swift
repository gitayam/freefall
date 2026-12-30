import Foundation

/// Which build this is: "Freefall Dev" (bundle id ai.freefall.app.dev, from
/// `make app-dev`) or the app itself. The dev build has its own permissions,
/// settings, brain port, log folder and History file, so it runs beside an
/// installed Freefall.app; the config, app notes and keys stay shared.
public enum AppFlavor {
    public static let isDev = isDev(bundleID: Bundle.main.bundleIdentifier)
    public static let name = isDev ? "Freefall Dev" : "Freefall"
    /// Where the brain this build starts listens. Each app refuses a brain it
    /// did not start, so two apps on one port leave one "Not reachable".
    /// 8780 keeps clear of 8766 to 8775, where the app's brain goes when
    /// another program holds 8765 (BrainProcess.fallbackPorts).
    public static let defaultBrainURL = isDev ? devBrainURL : Freefall.defaultBrainURL
    public static let devBrainURL = "ws://127.0.0.1:8780/v1/session"
    /// The folder under ~/Library/Logs for brain.log, so the two brains' logs
    /// never mix.
    public static let logFolder = isDev ? "Freefall Dev" : "Freefall"

    /// History in Application Support/Freefall. Each app saves its whole list,
    /// so two apps on one file would undo each other's tasks.
    public static let historyFile = isDev ? "history-dev.json" : "history.json"

    /// The dev build's first History is a copy of the app's, once: it starts
    /// with the tasks already run, then keeps its own.
    public static func seedDevHistory(at url: URL, fileManager fm: FileManager = .default) {
        let shared = url.deletingLastPathComponent().appendingPathComponent("history.json")
        guard url != shared, !fm.fileExists(atPath: url.path), fm.fileExists(atPath: shared.path) else { return }
        try? fm.copyItem(at: shared, to: url)
    }

    public static func isDev(bundleID: String?) -> Bool {
        bundleID?.hasSuffix(".dev") == true
    }
}
