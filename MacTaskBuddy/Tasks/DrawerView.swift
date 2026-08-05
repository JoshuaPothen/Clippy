import SwiftUI
import SwiftData

struct DrawerView: View {
    @Binding var isExpanded: Bool
    @Query(sort: \Project.createdAt) private var projects: [Project]
    @Environment(\.modelContext) private var modelContext
    @State private var isAddingProject = false
    @State private var newProjectName = ""
    // Only one project's reminders show at a time; whichever is open is "the last active
    // project" and is restored on next launch.
    @State private var expandedProjectID: UUID?

    init(isExpanded: Binding<Bool>) {
        _isExpanded = isExpanded
        _expandedProjectID = State(initialValue: AppStateStore.lastActiveProjectID)
    }

    var body: some View {
        VStack(spacing: 8) {
            Button {
                isExpanded.toggle()
            } label: {
                HStack {
                    Text("Projects")
                        .font(.caption.bold())
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 6) {
                    HStack {
                        if isAddingProject {
                            TextField("New project", text: $newProjectName)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit(addProject)
                        }
                        GlassIconButton(systemName: isAddingProject ? "checkmark" : "plus") {
                            if isAddingProject {
                                addProject()
                            } else {
                                isAddingProject = true
                            }
                        }
                        if isAddingProject {
                            GlassIconButton(systemName: "xmark") {
                                isAddingProject = false
                                newProjectName = ""
                            }
                        }
                    }

                    GlassPanel {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(projects) { project in
                                    ProjectRow(
                                        project: project,
                                        isExpanded: Binding(
                                            get: { expandedProjectID == project.id },
                                            set: { newValue in
                                                expandedProjectID = newValue ? project.id : nil
                                                AppStateStore.lastActiveProjectID = expandedProjectID
                                            }
                                        )
                                    )
                                }
                            }
                        }
                    }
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
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(project.reminders) { reminder in
                    ReminderRow(reminder: reminder)
                }

                HStack {
                    if isAddingReminder {
                        TextField("New reminder", text: $newReminderText)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit(addReminder)
                    }
                    GlassIconButton(systemName: isAddingReminder ? "checkmark" : "plus") {
                        if isAddingReminder {
                            addReminder()
                        } else {
                            isAddingReminder = true
                        }
                    }
                    if isAddingReminder {
                        GlassIconButton(systemName: "xmark") {
                            isAddingReminder = false
                            newReminderText = ""
                            hasDueDate = false
                            dueDate = Self.defaultDueDate()
                        }
                    }
                }

                if isAddingReminder {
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
                Spacer()
                GlassIconButton(systemName: "trash") {
                    modelContext.delete(project)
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

    private func addReminder() {
        guard !trimmedReminderText.isEmpty else { return }
        modelContext.insert(Reminder(text: trimmedReminderText, dueDate: hasDueDate ? dueDate : nil, project: project))
        newReminderText = ""
        hasDueDate = false
        dueDate = Self.defaultDueDate()
        isAddingReminder = false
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
