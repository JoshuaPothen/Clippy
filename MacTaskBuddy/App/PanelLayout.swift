import Foundation

/// Panel dimensions shared between the SwiftUI content (so it lays out at the right
/// size) and BuddyPanel's frame resize (so the window matches). Only height changes
/// when the drawer expands/collapses — width stays fixed to avoid a second axis of resize.
enum PanelLayout {
    static let width: CGFloat = 220
    static let collapsedHeight: CGFloat = 340
    static let expandedHeight: CGFloat = 560
}
