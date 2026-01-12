import SwiftUI
import AppKit

@main
struct ClaudeResetApp: App {
    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            if let image = loadMenuBarIcon() {
                Image(nsImage: image)
                    .renderingMode(.template)
            } else {
                Image(systemName: "clock.fill")
            }
        }
        .menuBarExtraStyle(.window)
    }

    private func loadMenuBarIcon() -> NSImage? {
        guard let resourcePath = Bundle.main.resourcePath else { return nil }
        let imagePath = (resourcePath as NSString).appendingPathComponent("MenuBarIcon.png")
        guard let image = NSImage(contentsOfFile: imagePath) else { return nil }

        // Don't set isTemplate here - let SwiftUI handle it with renderingMode
        image.size = NSSize(width: 18, height: 18)
        return image
    }
}
