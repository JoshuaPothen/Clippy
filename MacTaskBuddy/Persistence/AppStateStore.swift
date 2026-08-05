import Foundation
import CoreGraphics

/// Lightweight UI/session state persisted across launches via UserDefaults. Domain data
/// (Project/Reminder) lives in SwiftData; this is for things about the window and current
/// session that don't belong in that data model.
enum AppStateStore {
    // UserDefaults is documented as thread-safe for get/set; this app only ever
    // touches it from the main actor in practice, but that's not statically provable.
    nonisolated(unsafe) private static let defaults = UserDefaults.standard

    private enum Key {
        static let panelOriginX = "panelOriginX"
        static let panelOriginY = "panelOriginY"
        static let isDrawerExpanded = "isDrawerExpanded"
        static let expandedProjectIDs = "expandedProjectIDs"
        static let pomodoroProgress = "pomodoroProgress"
        static let pomodoroSessionMinutes = "pomodoroSessionMinutes"
        static let isPulsingAnimationEnabled = "isPulsingAnimationEnabled"
        static let isShowingCountdown = "isShowingCountdown"
    }

    static var panelOrigin: CGPoint? {
        get {
            guard defaults.object(forKey: Key.panelOriginX) != nil else { return nil }
            return CGPoint(x: defaults.double(forKey: Key.panelOriginX), y: defaults.double(forKey: Key.panelOriginY))
        }
        set {
            guard let newValue else { return }
            defaults.set(newValue.x, forKey: Key.panelOriginX)
            defaults.set(newValue.y, forKey: Key.panelOriginY)
        }
    }

    static var isDrawerExpanded: Bool {
        get { defaults.bool(forKey: Key.isDrawerExpanded) }
        set { defaults.set(newValue, forKey: Key.isDrawerExpanded) }
    }

    /// Projects can now be expanded independently, so this persists the whole set
    /// rather than a single "last active" one.
    static var expandedProjectIDs: Set<UUID> {
        get {
            let strings = defaults.stringArray(forKey: Key.expandedProjectIDs) ?? []
            return Set(strings.compactMap(UUID.init))
        }
        set { defaults.set(newValue.map(\.uuidString), forKey: Key.expandedProjectIDs) }
    }

    /// Restored as a paused snapshot only — a timer never silently resumes running after relaunch.
    static var pomodoroProgress: Double {
        get { defaults.double(forKey: Key.pomodoroProgress) }
        set { defaults.set(newValue, forKey: Key.pomodoroProgress) }
    }

    static var pomodoroSessionMinutes: Double {
        get {
            let stored = defaults.double(forKey: Key.pomodoroSessionMinutes)
            return stored > 0 ? stored : 25
        }
        set { defaults.set(newValue, forKey: Key.pomodoroSessionMinutes) }
    }

    // Read/written here from the menu bar (AppKit) and read in SwiftUI via matching
    // @AppStorage keys — UserDefaults is the shared source of truth, no notification needed.
    static var isPulsingAnimationEnabled: Bool {
        get {
            guard defaults.object(forKey: Key.isPulsingAnimationEnabled) != nil else { return true }
            return defaults.bool(forKey: Key.isPulsingAnimationEnabled)
        }
        set { defaults.set(newValue, forKey: Key.isPulsingAnimationEnabled) }
    }

    static var isShowingCountdown: Bool {
        get { defaults.bool(forKey: Key.isShowingCountdown) }
        set { defaults.set(newValue, forKey: Key.isShowingCountdown) }
    }
}
