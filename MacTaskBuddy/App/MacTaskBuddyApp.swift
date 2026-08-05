import SwiftUI

/// Non-activating panels never become key, which makes AppKit treat every click as a
/// "first click" that only activates the window instead of reaching the control (e.g. Button).
/// Accepting first mouse lets buttons/taps work immediately without stealing key status.
final class FirstClickHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

@main
struct MacTaskBuddyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // No WindowGroup on purpose — the panel is created and shown by AppDelegate
        // so we get full control over its style mask, level, and lifecycle.
        Settings {
            EmptyView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: BuddyPanel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let panel = BuddyPanel(contentRect: NSRect(x: 200, y: 160, width: 200, height: 260))
        panel.contentView = FirstClickHostingView(rootView: PanelContentView())
        panel.orderFrontRegardless()
        self.panel = panel

        NotificationCenter.default.addObserver(
            forName: .buddyClickThroughToggled,
            object: nil,
            queue: .main
        ) { [weak panel] note in
            guard let enabled = note.object as? Bool else { return }
            panel?.setClickThrough(enabled)
        }
    }
}
