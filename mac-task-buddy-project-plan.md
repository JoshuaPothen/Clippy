# Mac Task Buddy — Project Plan

A native macOS floating companion app: always-on-top animated character (Clippy-esque), driving a Pomodoro timer + progress bar, with a collapsible projects/reminders drawer underneath.

## Locked Decisions
- **Language/UI**: Swift + SwiftUI, hosted in a custom `NSPanel` (not a plain `NSWindow`) for floating/click-through/multi-space behavior.
- **Animation**: Lottie (via `lottie-ios`), authored in After Effects — leverages existing AE skill, avoids learning a new animation tool.
- **Persistence**: SwiftData, local only, no backend for v1.
- **Target**: macOS 14+ (SwiftData requirement).
- **Distribution**: Dev-signed for personal use first; notarization deferred until/unless shared publicly.

## Repo Structure
```
MacTaskBuddy/
  App/
    MacTaskBuddyApp.swift        // App entry, sets up NSPanel host
    BuddyPanel.swift             // NSPanel subclass: floating, transparent, click-through toggle
  Character/
    BuddyView.swift              // SwiftUI view hosting Lottie animation
    BuddyAnimations/              // .json Lottie exports (idle, celebrate, nag, focus, sleep)
    BuddyStateMachine.swift       // Maps app events -> animation state
  Pomodoro/
    PomodoroModel.swift          // Timer logic, @Published progress
    PomodoroRingView.swift       // Progress bar/ring UI
  Tasks/
    ProjectModel.swift           // SwiftData model
    ReminderModel.swift          // SwiftData model
    DrawerView.swift             // Collapsible DisclosureGroup-based list UI
  Persistence/
    DataStore.swift              // SwiftData container setup
  Resources/
    Assets.xcassets
README.md
```

## Build Phases

### Phase 0 — Project Scaffold
- New Xcode project (macOS App, SwiftUI lifecycle, SwiftData enabled)
- Get a plain colored SwiftUI view floating above other apps via `NSPanel` before touching anything else — prove the window mechanics first
- Verify: floats over full-screen apps, survives Space switches, click-through toggle works

### Phase 1 — Character Shell
- Integrate `lottie-ios` package
- Load one placeholder animation (idle loop) into the panel
- Confirm transparent background, correct sizing, no window shadow/chrome artifacts

### Phase 2 — Pomodoro Core
- `PomodoroModel`: start/pause/reset, `@Published var progress: Double`, session length config
- Ring or bar view driven by `progress`
- Wire timer completion → trigger a Lottie state change (e.g., "celebrate") to prove the state-machine bridge works end to end

### Phase 3 — Character State Machine
- Define the animation states you actually want (idle, focused, celebrating, nagging, sleeping — keep to ~4-5 for v1)
- `BuddyStateMachine` maps app events (timer tick, timer done, reminder due, idle >N min) to animation triggers
- Get AE exports for each state, drop into `BuddyAnimations/`

### Phase 4 — Projects & Reminders Drawer
- SwiftData models for `Project` and `Reminder`
- `DrawerView`: collapsible section(s) below/beside the character
- Panel resize animation (`NSAnimationContext`) when drawer expands/collapses — decide now whether drawer is part of the same panel or a second attached panel
- Basic CRUD UI: add/complete/delete

### Phase 5 — Reminder Triggers
- Local notifications or in-app "nag" animation when a reminder is due
- Decide: system notification vs. character animation vs. both

### Phase 6 — Polish & Persistence Pass
- App launch state restoration (position, last active project, timer state)
- Menu bar icon as fallback control surface (show/hide buddy, quit)
- Accessibility permission flow if adding global idle-detection later (not required for v1)

### Phase 7 — Packaging
- App icon, basic onboarding (drag character to a spot, explain click-through)
- Dev signing; revisit notarization only if distributing beyond your own machine

## Claude Code Working Notes
- Build and verify Phase 0 in isolation before adding any other phase — the windowing behavior is the highest-risk/most finicky part and everything else is conventional SwiftUI.
- Keep each animation state swappable behind `BuddyStateMachine` so placeholder Lottie files can be replaced later without touching logic code.
- Prefer small, testable increments per phase; ask for a working build after each phase rather than batching multiple phases into one session.
- Flag early if `NSPanel` + SwiftData + Lottie package resolution has any version conflicts in Package.swift — these are the three external dependencies most likely to cause setup friction.
