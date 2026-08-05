import AppKit

/// Borderless, floating, transparent panel that hosts the buddy's SwiftUI content.
final class BuddyPanel: NSPanel {
    // Shared with PanelContentView's own `.animation(...)` on the frame modifier so the
    // SwiftUI content's layout transition and the native window resize move in lockstep
    // instead of racing (a mismatch there reads as a "bounce").
    static let resizeAnimationDuration: TimeInterval = 0.25

    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        isFloatingPanel = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isMovableByWindowBackground = true
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        ignoresMouseEvents = false
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    /// Toggles between accepting clicks (normal) and passing them through to whatever is beneath the panel.
    func setClickThrough(_ enabled: Bool) {
        ignoresMouseEvents = enabled
    }

    /// Grows/shrinks the panel to match the drawer's collapsed/expanded content height.
    /// Keeps the top edge fixed so the character (anchored to the top of the content)
    /// never shifts on screen — only the bottom edge moves as the drawer opens/closes.
    func setContentHeight(_ height: CGFloat, animated: Bool) {
        var newFrame = frame
        let topY = frame.origin.y + frame.size.height
        newFrame.size.height = height
        newFrame.origin.y = topY - height

        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = Self.resizeAnimationDuration
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                context.allowsImplicitAnimation = true
                animator().setFrame(newFrame, display: true)
            }
        } else {
            setFrame(newFrame, display: true)
        }
    }
}
