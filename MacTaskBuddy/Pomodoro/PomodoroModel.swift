import Foundation
import AppKit

@MainActor
final class PomodoroModel: ObservableObject {
    @Published private(set) var progress: Double = 0
    @Published private(set) var isRunning = false
    @Published private(set) var didComplete = false
    @Published private(set) var sessionLength: TimeInterval

    private var timer: Timer?
    private var elapsed: TimeInterval = 0
    private let tickInterval: TimeInterval = 0.1

    /// initialProgress restores a paused snapshot from a prior launch — it never
    /// implies isRunning, so a timer never silently resumes counting on its own.
    init(sessionLength: TimeInterval = 25 * 60, initialProgress: Double = 0) {
        self.sessionLength = sessionLength
        self.progress = initialProgress
        self.elapsed = initialProgress * sessionLength
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        didComplete = false
        timer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    func reset() {
        pause()
        elapsed = 0
        progress = 0
        didComplete = false
    }

    /// Changing the session length always pauses and resets — a running countdown
    /// changing length out from under the user would be confusing.
    func setSessionLength(_ newLength: TimeInterval) {
        sessionLength = newLength
        reset()
    }

    /// Called by the view once it has reacted to a completed session (e.g. finished the celebrate animation).
    func acknowledgeCompletion() {
        didComplete = false
    }

    private func tick() {
        elapsed += tickInterval
        progress = min(elapsed / sessionLength, 1)
        if progress >= 1 {
            pause()
            didComplete = true
            NSSound(named: "Glass")?.play()
        }
    }
}
