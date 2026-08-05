import SwiftUI

/// Double-tap toggles click-through so the behavior stays verifiable without a debugger.
struct PanelContentView: View {
    // Short session for manual verification of the timer -> animation bridge.
    // Swap back to a real session length once session config UI exists.
    @StateObject private var pomodoro = PomodoroModel(sessionLength: 6)
    @State private var clickThrough = false
    @State private var buddyState: BuddyAnimationState = .idle

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                PomodoroRingView(progress: pomodoro.progress)
                    .frame(width: 140, height: 140)
                BuddyView(state: buddyState)
                    .frame(width: 110, height: 110)
            }
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                clickThrough.toggle()
                NotificationCenter.default.post(
                    name: .buddyClickThroughToggled,
                    object: clickThrough
                )
            }

            HStack(spacing: 16) {
                Button(pomodoro.isRunning ? "Pause" : "Start") {
                    pomodoro.isRunning ? pomodoro.pause() : pomodoro.start()
                }
                Button("Reset") {
                    pomodoro.reset()
                    buddyState = .idle
                }
            }
        }
        .padding(16)
        .frame(width: 200, height: 260)
        .onChange(of: pomodoro.didComplete) { _, didComplete in
            guard didComplete else { return }
            buddyState = .celebrating
            Task {
                try? await Task.sleep(for: .seconds(1))
                buddyState = .idle
                pomodoro.acknowledgeCompletion()
            }
        }
    }
}

extension Notification.Name {
    static let buddyClickThroughToggled = Notification.Name("buddyClickThroughToggled")
}
