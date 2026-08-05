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

    // All the current placeholder clips are pulse/scale loops, so "disable pulsing
    // animation" just means freeze on a static frame regardless of state for now.
    @AppStorage("isPulsingAnimationEnabled") private var isPulsingAnimationEnabled = true

    var body: some View {
        Group {
            if isPulsingAnimationEnabled {
                LottieView(animation: .named(state.rawValue))
                    .playing(loopMode: state.loopMode)
            } else {
                // Every placeholder clip's biggest/fully-scaled frame sits at the
                // midpoint of its loop, so freeze there instead of frame 0 (smallest).
                LottieView(animation: .named(state.rawValue))
                    .currentProgress(0.5)
            }
        }
        .frame(width: 160, height: 160)
    }
}
