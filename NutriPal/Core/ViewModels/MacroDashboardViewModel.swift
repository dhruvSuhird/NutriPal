import Foundation
import Combine

class MacroDashboardViewModel: ObservableObject {
    @Published var macroGoal: MacroGoal

    private var cancellables = Set<AnyCancellable>()
    private weak var userProfile: UserProfile?

    init(userProfile: UserProfile) {
        self.userProfile = userProfile
        self.macroGoal = MacroGoal(
            calories: Double(userProfile.calorieGoal),
            protein: Double(userProfile.proteinGoal),
            carbs: Double(userProfile.carbGoal),
            fat: Double(userProfile.fatGoal),
            sugar: Double(userProfile.sugarGoal),
            sodium: 2300,
            calcium: Double(userProfile.calciumGoal)
        )

        // Use weak reference to prevent retain cycles
        Publishers.CombineLatest4(
            userProfile.$calorieGoal,
            userProfile.$proteinGoal,
            userProfile.$carbGoal,
            userProfile.$fatGoal
        )
        .combineLatest(
            Publishers.CombineLatest(
                userProfile.$sugarGoal,
                userProfile.$calciumGoal
            )
        )
        .sink { [weak self] mainMacros, additionalMacros in
            let (cal, pro, carb, fat) = mainMacros
            let (sugar, calcium) = additionalMacros
            
            self?.macroGoal = MacroGoal(
                calories: Double(cal),
                protein: Double(pro),
                carbs: Double(carb),
                fat: Double(fat),
                sugar: Double(sugar),
                sodium: 2300,
                calcium: Double(calcium)
            )
        }
        .store(in: &cancellables)
    }
    
    deinit {
        cancellables.removeAll()
    }
}
