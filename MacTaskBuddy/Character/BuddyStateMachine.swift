import Foundation

/// Maps app events onto BuddyAnimationState so BuddyView never needs to know why
/// it's showing what it's showing. Keeps every state swappable behind this one type.
@MainActor
final class BuddyStateMachine: ObservableObject {
    @Published private(set) var state: BuddyAnimationState = .idle

    private var revertTask: Task<Void, Never>?

    func pomodoroStarted() {
        cancelRevert()
        state = .focused
    }

    func pomodoroPausedOrReset() {
        cancelRevert()
        state = .idle
    }

    func pomodoroCompleted() {
        cancelRevert()
        state = .celebrating
        scheduleRevert(after: .seconds(1), to: .idle)
    }

    func reminderDue() {
        cancelRevert()
        state = .nagging
        scheduleRevert(after: .seconds(2), to: .idle)
    }

    func idleTimeoutReached() {
        cancelRevert()
        state = .sleeping
    }

    func userBecameActive() {
        guard state == .sleeping else { return }
        cancelRevert()
        state = .idle
    }

    private func scheduleRevert(after duration: Duration, to nextState: BuddyAnimationState) {
        revertTask = Task {
            try? await Task.sleep(for: duration)
            guard !Task.isCancelled else { return }
            state = nextState
        }
    }

    private func cancelRevert() {
        revertTask?.cancel()
        revertTask = nil
    }
}
