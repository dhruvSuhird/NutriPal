
import Foundation
import SwiftUI

class OnboardingViewModel: ObservableObject {
    @Published var currentStep = 0
    @Published var isMovingForward = true
    public var userProfile: UserProfile
    
    init(userProfile: UserProfile) {
        self.userProfile = userProfile
    }
    
    func nextStep() {
        isMovingForward = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            self.currentStep += 1
        }
    }
    
    func previousStep() {
        isMovingForward = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            self.currentStep -= 1
        }
    }
    
    func calculateRecommendations() {
        let heightValue = Double(userProfile.height)
        let weightValue = Double(userProfile.currentWeight)
        
        let bmr = 88.362 + (13.397 * weightValue) + (4.799 * heightValue) - (5.677 * Double(userProfile.age))
        
        switch userProfile.goal {
        case .lose:
            userProfile.calorieGoal = Int(bmr * 1.2 - 500)
            userProfile.carbGoal = userProfile.calorieGoal * 40 / 100 / 4
            userProfile.proteinGoal = Int(weightValue * 1.6)
            userProfile.fatGoal = userProfile.calorieGoal * 30 / 100 / 9
        case .gain:
            userProfile.calorieGoal = Int(bmr * 1.5 + 500)
            userProfile.carbGoal = userProfile.calorieGoal * 45 / 100 / 4
            userProfile.proteinGoal = Int(weightValue * 1.8)
            userProfile.fatGoal = userProfile.calorieGoal * 25 / 100 / 9
        case .maintain:
            userProfile.calorieGoal = Int(bmr * 1.4)
            userProfile.carbGoal = userProfile.calorieGoal * 45 / 100 / 4
            userProfile.proteinGoal = Int(weightValue * 1.2)
            userProfile.fatGoal = userProfile.calorieGoal * 30 / 100 / 9
        case .muscle:
            userProfile.calorieGoal = Int(bmr * 1.6 + 300)
            userProfile.carbGoal = userProfile.calorieGoal * 40 / 100 / 4
            userProfile.proteinGoal = Int(weightValue * 2.0)
            userProfile.fatGoal = userProfile.calorieGoal * 25 / 100 / 9
        }
    }
    
    func completeOnboarding() {
        calculateRecommendations()
        userProfile.isOnboardingComplete = true
    }
}
