import SwiftUI
import SwiftData

struct DrawerView: View {
    @Binding var isExpanded: Bool
    @Binding var isAddingProject: Bool
    @Query(sort: \Project.createdAt) private var projects: [Project]
    @Environment(\.modelContext) private var modelContext
    @State private var newProjectName = ""
    // Any number of projects can have their reminders expanded at once; the whole set
    // is restored on next launch.
    @State private var expandedProjectIDs: Set<UUID>

    init(isExpanded: Binding<Bool>, isAddingProject: Binding<Bool>) {
        _isExpanded = isExpanded
        _isAddingProject = isAddingProject
        _expandedProjectIDs = State(initialValue: AppStateStore.expandedProjectIDs)
    }

    var body: some View {
        VStack(spacing: 8) {
            if isExpanded {
                VStack(spacing: 6) {
                    if isAddingProject {
                        HStack {
                            TextField("New project", text: $newProjectName)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit(addProject)
                            GlassIconButton(systemName: "checkmark", action: addProject)
                            GlassIconButton(systemName: "xmark") {
                                isAddingProject = false
                                newProjectName = ""
                            }
                        }
                    }

                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(projects) { project in
                                ProjectRow(
                                    project: project,
                                    isExpanded: Binding(
                                        get: { expandedProjectIDs.contains(project.id) },
                                        set: { newValue in
                                            if newValue {
                                                expandedProjectIDs.insert(project.id)
                                            } else {
                                                expandedProjectIDs.remove(project.id)
                                            }
                                            AppStateStore.expandedProjectIDs = expandedProjectIDs
                                        }
                                    )
                                )
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                    .frame(maxHeight: .infinity)
                }
            }
        }
        .font(.caption)
    }

    private var trimmedProjectName: String {
        newProjectName.trimmingCharacters(in: .whitespaces)
    }

    private func addProject() {
        guard !trimmedProjectName.isEmpty else { return }
        modelContext.insert(Project(name: trimmedProjectName))
        newProjectName = ""
        isAddingProject = false
    }
}

private struct ProjectRow: View {
    @Bindable var project: Project
    @Binding var isExpanded: Bool
    @Environment(\.modelContext) private var modelContext
    @State private var isAddingReminder = false
    @State private var newReminderText = ""
    @State private var hasDueDate = false
    @State private var dueDate = Self.defaultDueDate()

    var body: some View {
        GlassPanel {
            DisclosureGroup(isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(project.reminders) { reminder in
                        ReminderRow(reminder: reminder)
                    }

                    if isAddingReminder {
                        HStack {
                            TextField("New reminder", text: $newReminderText)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit(addReminder)
                            GlassIconButton(systemName: "checkmark", action: addReminder)
                            GlassIconButton(systemName: "xmark") {
                                isAddingReminder = false
                                newReminderText = ""
                                hasDueDate = false
                                dueDate = Self.defaultDueDate()
                            }
                        }

                        Toggle("Remind me", isOn: $hasDueDate)
                        if hasDueDate {
                            DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(.compact)
                                .labelsHidden()
                        }
                    }
                }
                .padding(.leading, 8)
                .padding(.top, 4)
            } label: {
                HStack {
                    Text(project.name)
                        .font(.system(size: 13, weight: .bold))
                    Spacer()
                    GlassIconButton(systemName: "plus") {
                        isExpanded = true
                        isAddingReminder = true
                    }
                    GlassIconButton(systemName: "trash") {
                        modelContext.delete(project)
                    }
                }
            }
        }
    }

    private var trimmedReminderText: String {
        newReminderText.trimmingCharacters(in: .whitespaces)
    }

    private static func defaultDueDate() -> Date {
        Calendar.current.date(byAdding: .minute, value: 1, to: Date()) ?? Date().addingTimeInterval(60)
    }

    // Field stays open after adding — only the X button closes it — so several
    // reminders can be added back-to-back without re-opening it each time.
    private func addReminder() {
        guard !trimmedReminderText.isEmpty else { return }
        modelContext.insert(Reminder(text: trimmedReminderText, dueDate: hasDueDate ? dueDate : nil, project: project))
        newReminderText = ""
        hasDueDate = false
        dueDate = Self.defaultDueDate()
    }
}

private struct ReminderRow: View {
    @Bindable var reminder: Reminder
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        HStack {
            Button {
                reminder.isCompleted.toggle()
            } label: {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 0) {
                Text(reminder.text)
                    .strikethrough(reminder.isCompleted)
                    .foregroundStyle(reminder.isCompleted ? .secondary : .primary)
                if let dueDate = reminder.dueDate {
                    Text(dueDate, style: .time)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button {
                modelContext.delete(reminder)
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(.plain)
        }
    }
}
