import Foundation
import SwiftData
import UserNotifications

/// Polls SwiftData for reminders whose dueDate has passed. Triggers the buddy's nagging
/// animation (primary channel — the whole point of a floating companion) and posts a
/// system notification as a backup for when the panel is click-through or off in a
/// background Space.
@MainActor
final class ReminderDueWatcher: ObservableObject {
    private let stateMachine: BuddyStateMachine
    private var modelContext: ModelContext?
    private var timer: Timer?
    private let pollInterval: TimeInterval = 5

    init(stateMachine: BuddyStateMachine) {
        self.stateMachine = stateMachine
    }

    func start(modelContext: ModelContext) {
        self.modelContext = modelContext
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.checkDueReminders() }
        }
        checkDueReminders()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func checkDueReminders() {
        guard let modelContext else { return }

        let descriptor = FetchDescriptor<Reminder>(
            predicate: #Predicate { reminder in
                reminder.isCompleted == false && reminder.notifiedAt == nil && reminder.dueDate != nil
            }
        )
        guard let candidates = try? modelContext.fetch(descriptor) else { return }

        let now = Date()
        let due = candidates.filter { ($0.dueDate ?? .distantFuture) <= now }
        guard !due.isEmpty else { return }

        stateMachine.reminderDue()
        for reminder in due {
            reminder.notifiedAt = now
            postNotification(for: reminder)
        }
    }

    private func postNotification(for reminder: Reminder) {
        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = reminder.text
        content.sound = .default

        let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
