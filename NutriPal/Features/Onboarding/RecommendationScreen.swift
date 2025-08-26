import SwiftUI

struct RecommendationScreen: View {
    @EnvironmentObject var profile: UserProfile
    @EnvironmentObject var onboardingVM: OnboardingViewModel
    @State private var showConfetti = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                        .scaleEffect(showConfetti ? 1.2 : 1.0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.6), value: showConfetti)
                    
                    Text("Congratulations")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("your custom plan is ready!")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 15) {
                    Text("You should \(goalActionText()):")
                        .font(.headline)
                    
                    Text("\(profile.currentWeight) kg")
                        .font(.title)
                        .fontWeight(.bold)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                VStack(alignment: .leading, spacing: 15) {
                    Text("Daily Recommendation")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("You can edit this any time")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        MacroCard(title: "Calories", value: "\(profile.calorieGoal)", color: .black)
                        MacroCard(title: "Carbs", value: "\(profile.carbGoal)g", color: .orange)
                        MacroCard(title: "Protein", value: "\(profile.proteinGoal)g", color: .red)
                        MacroCard(title: "Fats", value: "\(profile.fatGoal)g", color: .blue)
                    }
                }
                
                Button("Start Your Journey") {
                    onboardingVM.completeOnboarding()
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green)
                .cornerRadius(12)
            }
            .padding()
        }
        .onAppear {
            showConfetti = true
            onboardingVM.calculateRecommendations()
        }
    }
    
    private func goalActionText() -> String {
        switch profile.goal {
        case .lose: return "Lose to"
        case .gain: return "Gain to"
        case .maintain: return "Maintain"
        case .muscle: return "Build muscle at"
        }
    }
}
