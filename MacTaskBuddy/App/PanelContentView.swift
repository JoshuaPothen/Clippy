import SwiftUI

/// Double-tap toggles click-through so the behavior stays verifiable without a debugger.
struct PanelContentView: View {
    // Short session for manual verification of the timer -> animation bridge.
    // Swap back to a real session length once session config UI exists.
    @StateObject private var pomodoro = PomodoroModel(sessionLength: 6)
    @StateObject private var stateMachine: BuddyStateMachine
    @StateObject private var reminderWatcher: ReminderDueWatcher
    @Environment(\.modelContext) private var modelContext
    @State private var clickThrough = false
    @State private var isDrawerExpanded = false

    init() {
        let machine = BuddyStateMachine()
        _stateMachine = StateObject(wrappedValue: machine)
        _reminderWatcher = StateObject(wrappedValue: ReminderDueWatcher(stateMachine: machine))
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                PomodoroRingView(progress: pomodoro.progress)
                    .frame(width: 140, height: 140)
                BuddyView(state: stateMachine.state)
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
                    if pomodoro.isRunning {
                        pomodoro.pause()
                        stateMachine.pomodoroPausedOrReset()
                    } else {
                        pomodoro.start()
                        stateMachine.pomodoroStarted()
                    }
                }
                Button("Reset") {
                    pomodoro.reset()
                    stateMachine.pomodoroPausedOrReset()
                }
            }

            // Temporary manual triggers standing in for the idle-detection subsystem
            // (Phase 6) so the state machine's remaining branch is verifiable now.
            // Remove once that subsystem fires these events itself. Reminder-due is
            // no longer here — ReminderDueWatcher fires it for real.
            HStack(spacing: 10) {
                Button("Sleep") { stateMachine.idleTimeoutReached() }
                Button("Wake") { stateMachine.userBecameActive() }
            }

            Divider()

            DrawerView(isExpanded: $isDrawerExpanded)
        }
        .padding(16)
        .frame(width: PanelLayout.width, height: isDrawerExpanded ? PanelLayout.expandedHeight : PanelLayout.collapsedHeight)
        .onChange(of: pomodoro.didComplete) { _, didComplete in
            guard didComplete else { return }
            stateMachine.pomodoroCompleted()
            pomodoro.acknowledgeCompletion()
        }
        .onChange(of: isDrawerExpanded) { _, isExpanded in
            NotificationCenter.default.post(name: .buddyDrawerToggled, object: isExpanded)
        }
        .onAppear {
            reminderWatcher.start(modelContext: modelContext)
        }
        .onDisappear {
            reminderWatcher.stop()
        }
    }
}

extension Notification.Name {
    static let buddyClickThroughToggled = Notification.Name("buddyClickThroughToggled")
    static let buddyDrawerToggled = Notification.Name("buddyDrawerToggled")
}
