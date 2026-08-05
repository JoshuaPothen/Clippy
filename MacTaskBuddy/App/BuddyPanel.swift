import AppKit

/// Borderless, floating, transparent panel that hosts the buddy's SwiftUI content.
final class BuddyPanel: NSPanel {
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
    /// Keeps the bottom-left origin fixed so the window grows upward, away from the Dock.
    func setContentHeight(_ height: CGFloat, animated: Bool) {
        var newFrame = frame
        newFrame.size.height = height

        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.25
                context.allowsImplicitAnimation = true
                animator().setFrame(newFrame, display: true)
            }
        } else {
            setFrame(newFrame, display: true)
        }
    }
}
