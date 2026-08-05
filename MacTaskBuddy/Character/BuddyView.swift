import SwiftUI
import Lottie

/// The animation clip currently driving BuddyView. A real BuddyStateMachine (Phase 3)
/// will map many more app events onto states like this.
enum BuddyAnimationState: String {
    case idle
    case celebrating = "celebrate"

    var loopMode: LottieLoopMode {
        switch self {
        case .idle: .loop
        case .celebrating: .playOnce
        }
    }
}

/// Hosts the buddy's current Lottie animation.
struct BuddyView: View {
    var state: BuddyAnimationState = .idle

    var body: some View {
        LottieView(animation: .named(state.rawValue))
            .playing(loopMode: state.loopMode)
            .frame(width: 160, height: 160)
    }
}
