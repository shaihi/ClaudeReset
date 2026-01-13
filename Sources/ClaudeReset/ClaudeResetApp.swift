import SwiftUI
import AppKit

@main
struct ClaudeResetApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var viewModel: SchedulerViewModel!

    func applicationDidFinishLaunching(_ notification: Notification) {
        viewModel = SchedulerViewModel()
        setupStatusItem()
        setupPopover()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            // Use SF Symbol for reliable template rendering
            let image = NSImage(systemSymbolName: "clock.arrow.circlepath", accessibilityDescription: "ClaudeReset")
            image?.isTemplate = true
            button.image = image

            button.imagePosition = .imageOnly
            button.action = #selector(handleClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
    }

    private func setupPopover() {
        popover = NSPopover()
        popover.contentSize = NSSize(width: 320, height: 400)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: ContentView(viewModel: viewModel))
    }

    @objc private func handleClick(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }

        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            togglePopover()
        }
    }

    private func togglePopover() {
        guard let button = statusItem.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()

        let launchItem = NSMenuItem(
            title: viewModel.launchAtLogin ? "✓ Launch at Login" : "Launch at Login",
            action: #selector(toggleLaunchAtLogin),
            keyEquivalent: ""
        )
        launchItem.target = self
        menu.addItem(launchItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(
            title: "Quit",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func toggleLaunchAtLogin() {
        viewModel.launchAtLogin.toggle()
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    private func loadMenuBarIcon() -> NSImage? {
        guard let resourcePath = Bundle.main.resourcePath else { return nil }

        let imagePath = (resourcePath as NSString).appendingPathComponent("MenuBarIcon.png")
        let imagePath2x = (resourcePath as NSString).appendingPathComponent("MenuBarIcon@2x.png")

        let image = NSImage(size: NSSize(width: 18, height: 18))

        // Add 1x representation
        if let rep1x = NSImageRep(contentsOfFile: imagePath) {
            rep1x.size = NSSize(width: 18, height: 18)
            image.addRepresentation(rep1x)
        }

        // Add 2x representation for retina
        if let rep2x = NSImageRep(contentsOfFile: imagePath2x) {
            rep2x.size = NSSize(width: 18, height: 18)
            image.addRepresentation(rep2x)
        }

        guard !image.representations.isEmpty else { return nil }

        image.isTemplate = true
        return image
    }
}
