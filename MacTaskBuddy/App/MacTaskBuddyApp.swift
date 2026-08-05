import SwiftUI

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

        let panel = BuddyPanel(contentRect: NSRect(x: 200, y: 200, width: 160, height: 160))
        panel.contentView = NSHostingView(rootView: PanelContentView())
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
