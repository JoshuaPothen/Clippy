import SwiftUI

struct PanelContentView: View {
    @StateObject private var pomodoro: PomodoroModel
    @StateObject private var stateMachine: BuddyStateMachine
    @StateObject private var reminderWatcher: ReminderDueWatcher
    @Environment(\.modelContext) private var modelContext
    @State private var isDrawerExpanded: Bool
    @State private var isAddingProject = false
    // Click-through now lives in the menu bar (AppDelegate) since it's an AppKit-level
    // window property, not SwiftUI state.
    @AppStorage("isShowingCountdown") private var isShowingCountdown = false

    private static let sessionPresets: [Double] = [5, 15, 25, 45]

    init() {
        let machine = BuddyStateMachine()
        _stateMachine = StateObject(wrappedValue: machine)
        _reminderWatcher = StateObject(wrappedValue: ReminderDueWatcher(stateMachine: machine))
        _pomodoro = StateObject(wrappedValue: PomodoroModel(
            sessionLength: AppStateStore.pomodoroSessionMinutes * 60,
            initialProgress: AppStateStore.pomodoroProgress
        ))
        _isDrawerExpanded = State(initialValue: AppStateStore.isDrawerExpanded)
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                PomodoroRingView(progress: pomodoro.progress)
                    .frame(width: 140, height: 140)
                BuddyView(state: stateMachine.state)
                    .frame(width: 110, height: 110)
                if isShowingCountdown {
                    Text(remainingTimeText)
                        .font(.system(size: 22, weight: .heavy, design: .rounded).monospacedDigit())
                        .foregroundStyle(.white)
                }
            }

            GlassPanel {
                HStack(spacing: 14) {
                    GlassIconButton(
                        systemName: pomodoro.isRunning ? "pause.fill" : "play.fill",
                        isProminent: true
                    ) {
                        if pomodoro.isRunning {
                            pomodoro.pause()
                            stateMachine.pomodoroPausedOrReset()
                        } else {
                            pomodoro.start()
                            stateMachine.pomodoroStarted()
                        }
                    }
                    GlassIconButton(systemName: "arrow.counterclockwise") {
                        pomodoro.reset()
                        stateMachine.pomodoroPausedOrReset()
                    }
                    Menu {
                        ForEach(Self.sessionPresets, id: \.self) { minutes in
                            Button("\(Int(minutes)) min") {
                                pomodoro.setSessionLength(minutes * 60)
                                stateMachine.pomodoroPausedOrReset()
                                AppStateStore.pomodoroSessionMinutes = minutes
                            }
                        }
                    } label: {
                        Image(systemName: "timer")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(width: 32, height: 32)
                    }
                    .menuStyle(.borderlessButton)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial, in: Circle())
                    .disabled(pomodoro.isRunning)
                }
            }

            // BuddyStateMachine.idleTimeoutReached()/userBecameActive() (the "sleeping"
            // state) aren't wired to anything yet — real idle-detection needs Accessibility
            // permission and is out of scope for v1 per the plan. No UI trigger for now.
            GlassPanel {
                HStack(spacing: 14) {
                    GlassIconButton(systemName: "folder.fill", isProminent: isDrawerExpanded) {
                        isDrawerExpanded.toggle()
                    }
                    GlassIconButton(systemName: "plus") {
                        isDrawerExpanded = true
                        isAddingProject = true
                    }
                }
            }

            DrawerView(isExpanded: $isDrawerExpanded, isAddingProject: $isAddingProject)
        }
        .padding(16)
        .frame(width: PanelLayout.width)
        // No fixed expanded height — the window itself is resized (by BuddyPanel, down to
        // the bottom of the screen) and this just fills whatever height it's given.
        .frame(maxHeight: isDrawerExpanded ? .infinity : PanelLayout.collapsedHeight, alignment: .top)
        .animation(.easeInOut(duration: BuddyPanel.resizeAnimationDuration), value: isDrawerExpanded)
        .onChange(of: pomodoro.didComplete) { _, didComplete in
            guard didComplete else { return }
            stateMachine.pomodoroCompleted()
            pomodoro.acknowledgeCompletion()
        }
        .onChange(of: isDrawerExpanded) { _, isExpanded in
            NotificationCenter.default.post(name: .buddyDrawerToggled, object: isExpanded)
            AppStateStore.isDrawerExpanded = isExpanded
        }
        .onChange(of: pomodoro.progress) { _, progress in
            AppStateStore.pomodoroProgress = progress
        }
        .onAppear {
            reminderWatcher.start(modelContext: modelContext)
        }
        .onDisappear {
            reminderWatcher.stop()
        }
    }

    private var remainingTimeText: String {
        let remaining = max(0, pomodoro.sessionLength * (1 - pomodoro.progress))
        let totalSeconds = Int(remaining.rounded())
        return String(format: "%d:%02d", totalSeconds / 60, totalSeconds % 60)
    }
}

extension Notification.Name {
    static let buddyDrawerToggled = Notification.Name("buddyDrawerToggled")
}
