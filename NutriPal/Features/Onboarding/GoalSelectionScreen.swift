import SwiftUI

struct GoalSelectionScreen: View {
    @EnvironmentObject var profile: UserProfile
    @EnvironmentObject var onboardingVM: OnboardingViewModel
    @State private var showContent = false
    
    var body: some View {
        VStack(spacing: 30) {
            ProgressBar(currentStep: 3, totalSteps: 4)
            
            VStack(alignment: .leading, spacing: 20) {
                Text("What's your goal?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Choose your primary fitness objective")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
//            LazyVGrid(columns: [
//                GridItem(.flexible()),
//                GridItem(.flexible())
//            ], spacing: 16) {
//                ForEach(WeightGoal.allCases, id: \.self) { goal in
//                    GoalCard(
//                        goal: goal,
//                        isSelected: profile.goal == goal
//                    ) {
//                        withAnimation(.spring()) {
//                            profile.goal = goal
//                        }
//                    }
//                }
//            }
            
            if showContent {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(WeightGoal.allCases, id: \.self) { goal in
                        GoalCard(
                            goal: goal,
                            isSelected: profile.goal == goal
                        ) {
                            withAnimation(.spring()) {
                                profile.goal = goal
                            }
                        }
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.8)))
            } else {
                // Placeholder to maintain layout
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 260) // Approximate height of the grid
            }
            
            Spacer()
            
            HStack {
                Button("Back") {
                    onboardingVM.previousStep()
                }
                .foregroundColor(.secondary)
                
                Spacer()
                
                Button("Continue") {
                    onboardingVM.nextStep()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .onAppear {
            // Delay the content appearance to allow transition to complete
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.4)) {
                    showContent = true
                }
            }
        }
    }
}

struct GoalCard: View {
    let goal: WeightGoal
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: goal.icon)
                    .font(.system(size: 40))
                    .foregroundColor(isSelected ? .white : goal.color)
                
                Text(goal.rawValue)
                    .font(.headline)
                    .foregroundColor(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .frame(height: 120)
            .frame(maxWidth: .infinity)
            .background(isSelected ? goal.color : Color(.systemGray6))
            .cornerRadius(16)
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3), value: isSelected)
        }
    }
}
