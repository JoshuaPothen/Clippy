import Foundation

@MainActor
final class PomodoroModel: ObservableObject {
    @Published private(set) var progress: Double = 0
    @Published private(set) var isRunning = false
    @Published private(set) var didComplete = false

    let sessionLength: TimeInterval

    private var timer: Timer?
    private var elapsed: TimeInterval = 0
    private let tickInterval: TimeInterval = 0.1

    init(sessionLength: TimeInterval = 25 * 60) {
        self.sessionLength = sessionLength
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
        }
    }
}
