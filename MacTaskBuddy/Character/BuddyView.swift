import SwiftUI
import Lottie

/// Hosts the buddy's current Lottie animation. Placeholder plays "idle" on loop
/// until BuddyStateMachine (Phase 3) drives state changes.
struct BuddyView: View {
    var body: some View {
        LottieView(animation: .named("idle"))
            .playing(loopMode: .loop)
            .frame(width: 160, height: 160)
    }
}
