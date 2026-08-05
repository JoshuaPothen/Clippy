import SwiftUI
import Lottie

/// The animation clip currently driving BuddyView. BuddyStateMachine maps app events onto these.
enum BuddyAnimationState: String {
    case idle
    case focused
    case celebrating = "celebrate"
    case nagging
    case sleeping

    var loopMode: LottieLoopMode {
        switch self {
        case .idle, .focused, .nagging, .sleeping: .loop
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
