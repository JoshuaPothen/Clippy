import SwiftUI

/// Phase 0 placeholder: a plain colored view to prove the panel floats correctly.
/// Right-click toggles click-through so both behaviors are verifiable without a debugger.
struct PanelContentView: View {
    @State private var clickThrough = false

    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color.accentColor.opacity(0.85))
            .overlay(
                Text(clickThrough ? "click-through ON" : "click-through OFF")
                    .font(.caption)
                    .foregroundStyle(.white)
            )
            .frame(width: 160, height: 160)
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                clickThrough.toggle()
                NotificationCenter.default.post(
                    name: .buddyClickThroughToggled,
                    object: clickThrough
                )
            }
    }
}

extension Notification.Name {
    static let buddyClickThroughToggled = Notification.Name("buddyClickThroughToggled")
}
