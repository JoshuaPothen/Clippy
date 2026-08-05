import SwiftUI
import UserNotifications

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
    private var statusItem: NSStatusItem?
    private var toggleVisibilityMenuItem: NSMenuItem?
    private var clickThroughMenuItem: NSMenuItem?
    private var pulsingAnimationMenuItem: NSMenuItem?
    private var showCountdownMenuItem: NSMenuItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        UNUserNotificationCenter.current().delegate = self

        let isDrawerExpanded = AppStateStore.isDrawerExpanded
        let collapsedSize = CGSize(width: PanelLayout.width, height: PanelLayout.collapsedHeight)
        let origin = Self.restorableOrigin(size: collapsedSize)
        let height = isDrawerExpanded
            ? BuddyPanel.expandedHeightFillingScreen(
                topY: origin.y + collapsedSize.height,
                x: origin.x + collapsedSize.width / 2
            )
            : PanelLayout.collapsedHeight
        let panelSize = CGSize(width: PanelLayout.width, height: height)

        let panel = BuddyPanel(contentRect: NSRect(origin: origin, size: panelSize))
        panel.contentView = FirstClickHostingView(
            rootView: PanelContentView().modelContainer(DataStore.container)
        )
        panel.delegate = self
        panel.orderFrontRegardless()
        self.panel = panel

        setUpStatusItem()

        NotificationCenter.default.addObserver(
            forName: .buddyDrawerToggled,
            object: nil,
            queue: .main
        ) { [weak panel] note in
            guard let isExpanded = note.object as? Bool, let panel else { return }
            let height = isExpanded ? panel.expandedHeightFillingScreen() : PanelLayout.collapsedHeight
            panel.setContentHeight(height, animated: true)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let panel {
            AppStateStore.panelOrigin = panel.frame.origin
        }
    }

    /// Falls back to the default spot if nothing was saved, or if the saved position
    /// no longer lands on any connected screen (e.g. an external display was unplugged).
    private static func restorableOrigin(size: CGSize) -> CGPoint {
        let fallback = CGPoint(x: 200, y: 160)
        guard let saved = AppStateStore.panelOrigin else { return fallback }
        let savedFrame = CGRect(origin: saved, size: size)
        let isOnScreen = NSScreen.screens.contains { $0.frame.intersects(savedFrame) }
        return isOnScreen ? saved : fallback
    }

    private func setUpStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let icon = NSImage(systemSymbolName: "face.smiling", accessibilityDescription: "MacTaskBuddy")
        icon?.isTemplate = true
        item.button?.image = icon

        let menu = NSMenu()
        let toggleItem = NSMenuItem(title: "Hide Buddy", action: #selector(toggleBuddyVisibility), keyEquivalent: "")
        toggleItem.target = self
        menu.addItem(toggleItem)
        menu.addItem(.separator())

        let clickThroughItem = NSMenuItem(title: "Click-Through", action: #selector(toggleClickThrough), keyEquivalent: "")
        clickThroughItem.target = self
        clickThroughItem.state = .off
        menu.addItem(clickThroughItem)
        clickThroughMenuItem = clickThroughItem

        let pulsingItem = NSMenuItem(title: "Pulsing Animation", action: #selector(togglePulsingAnimation), keyEquivalent: "")
        pulsingItem.target = self
        pulsingItem.state = AppStateStore.isPulsingAnimationEnabled ? .on : .off
        menu.addItem(pulsingItem)
        pulsingAnimationMenuItem = pulsingItem

        let countdownItem = NSMenuItem(title: "Show Time Remaining", action: #selector(toggleShowCountdown), keyEquivalent: "")
        countdownItem.target = self
        countdownItem.state = AppStateStore.isShowingCountdown ? .on : .off
        menu.addItem(countdownItem)
        showCountdownMenuItem = countdownItem

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit MacTaskBuddy", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        item.menu = menu
        statusItem = item
        toggleVisibilityMenuItem = toggleItem
    }

    @objc private func toggleBuddyVisibility() {
        guard let panel else { return }
        if panel.isVisible {
            panel.orderOut(nil)
            toggleVisibilityMenuItem?.title = "Show Buddy"
        } else {
            panel.orderFrontRegardless()
            toggleVisibilityMenuItem?.title = "Hide Buddy"
        }
    }

    @objc private func toggleClickThrough() {
        guard let panel else { return }
        let newValue = !panel.ignoresMouseEvents
        panel.setClickThrough(newValue)
        clickThroughMenuItem?.state = newValue ? .on : .off
    }

    @objc private func togglePulsingAnimation() {
        let newValue = !AppStateStore.isPulsingAnimationEnabled
        AppStateStore.isPulsingAnimationEnabled = newValue
        pulsingAnimationMenuItem?.state = newValue ? .on : .off
    }

    @objc private func toggleShowCountdown() {
        let newValue = !AppStateStore.isShowingCountdown
        AppStateStore.isShowingCountdown = newValue
        showCountdownMenuItem?.state = newValue ? .on : .off
    }
}

extension AppDelegate: NSWindowDelegate {
    func windowDidMove(_ notification: Notification) {
        guard let window = notification.object as? NSWindow else { return }
        AppStateStore.panelOrigin = window.frame.origin
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    // Without this, the system suppresses banners while the app is frontmost —
    // but this "app" is just a floating panel the user is meant to see them in front of.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
