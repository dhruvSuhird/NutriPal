import SwiftUI

struct OnboardingFlow: View {
    @EnvironmentObject var profile: UserProfile
    @StateObject private var onboardingVM: OnboardingViewModel
    
    init() {
        self._onboardingVM = StateObject(wrappedValue: OnboardingViewModel(userProfile: UserProfile()))
    }
    
    var body: some View {
        ZStack {
            Group {
                switch onboardingVM.currentStep {
                case 0: WelcomeScreen()
                case 1: PersonalInfoScreen()
                case 2: PhysicalInfoScreen()
                case 3: GoalSelectionScreen()
                case 4: RecommendationScreen()
                default: WelcomeScreen()
                }
            }
            .transition(
                .asymmetric(
                    insertion: .move(edge: onboardingVM.isMovingForward ? .trailing : .leading)
                        .combined(with: .opacity),
                    removal: .move(edge: onboardingVM.isMovingForward ? .leading : .trailing)
                        .combined(with: .opacity)
                )
            )
        }
        .animation(.easeInOut(duration: 0.35), value: onboardingVM.currentStep)
        .environmentObject(onboardingVM)
        .onAppear {
            onboardingVM.userProfile = profile
        }
    }
}
