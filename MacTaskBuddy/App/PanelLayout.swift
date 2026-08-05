import Foundation

/// Panel dimensions shared between the SwiftUI content (so it lays out at the right
/// size) and BuddyPanel's frame resize (so the window matches). Only height changes
/// when the drawer expands/collapses — width stays fixed to avoid a second axis of resize.
/// There's no fixed "expanded" height — BuddyPanel computes that dynamically so the
/// drawer fills down to the bottom of the screen.
enum PanelLayout {
    static let width: CGFloat = 220
    static let collapsedHeight: CGFloat = 340
}
