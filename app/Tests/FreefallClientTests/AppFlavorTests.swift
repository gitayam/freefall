import Foundation
import Testing
@testable import FreefallClient
@testable import FreefallCore

/// "Freefall Dev" (make app-dev) runs beside an installed Freefall.app: its own
/// brain port, brain log folder and History file. Each app refuses a brain it
/// did not start, so two apps on 8765 left one of them "Not reachable".
struct AppFlavorTests {
    @Test func onlyADevBundleIDIsTheDevBuild() {
        #expect(AppFlavor.isDev(bundleID: "ai.freefall.app.dev"))
        #expect(!AppFlavor.isDev(bundleID: "ai.freefall.app"))
        #expect(!AppFlavor.isDev(bundleID: nil))
        // The test runner is not the dev build: the app's own values.
        #expect(!AppFlavor.isDev)
        #expect(AppFlavor.defaultBrainURL == Freefall.defaultBrainURL)
        #expect(AppFlavor.logFolder == "Freefall" && AppFlavor.historyFile == "history.json")
        #expect(BrainProcess.defaultLogURL.path.hasSuffix("/Library/Logs/Freefall/brain.log"))
    }

    @Test func theDevBrainPortStaysClearOfTheAppsPortAndItsFallbacks() throws {
        let app = try #require(BrainLaunch.localEndpoint(Freefall.defaultBrainURL)).port
        let dev = try #require(BrainLaunch.localEndpoint(AppFlavor.devBrainURL)).port
        let appPorts = app...(app + BrainProcess.fallbackPorts)
        let devPorts = dev...(dev + BrainProcess.fallbackPorts)
        #expect(!appPorts.overlaps(devPorts), "app \(appPorts), dev \(devPorts)")
        #expect(BrainLaunch.checkSessionURL(AppFlavor.devBrainURL) == .ok(URL(string: AppFlavor.devBrainURL)!))
    }

    @Test func theDevHistoryStartsAsACopyOfTheAppsOnce() throws {
        let fm = FileManager.default
        let dir = fm.temporaryDirectory.appendingPathComponent("freefall-flavor-\(UUID().uuidString)")
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: dir) }
        let shared = dir.appendingPathComponent("history.json")
        let dev = dir.appendingPathComponent("history-dev.json")

        AppFlavor.seedDevHistory(at: dev)  // nothing to copy yet
        #expect(!fm.fileExists(atPath: dev.path))

        try Data("[1]".utf8).write(to: shared)
        AppFlavor.seedDevHistory(at: dev)
        #expect(try Data(contentsOf: dev) == Data("[1]".utf8))

        // Later runs keep the dev build's own list, and never touch the app's.
        try Data("[2]".utf8).write(to: dev)
        try Data("[3]".utf8).write(to: shared)
        AppFlavor.seedDevHistory(at: dev)
        #expect(try Data(contentsOf: dev) == Data("[2]".utf8))
        #expect(try Data(contentsOf: shared) == Data("[3]".utf8))
        AppFlavor.seedDevHistory(at: shared)  // the app's own file is never a copy target
        #expect(try Data(contentsOf: shared) == Data("[3]".utf8))
    }
}
