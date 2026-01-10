import SwiftUI

@main
struct ClaudeResetApp: App {
    var body: some Scene {
        MenuBarExtra("ClaudeReset", systemImage: "arrow.clockwise.circle") {
            ContentView()
        }
        .menuBarExtraStyle(.window)
    }
}
