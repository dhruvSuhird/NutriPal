
import Foundation
import SwiftUICore

enum Gender: String, CaseIterable, Identifiable {
    case male, female
    var id: String { rawValue }
}

final class UserProfile: ObservableObject{
    // Basic Info
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var gender: Gender = .male
    @Published var dob: String = "23/09/2003" {
        didSet {
            // Clear age cache when DOB changes
            _cachedAge = nil
        }
    }
    
    // Physical Info
    @Published var goalWeight: Int = 85
    @Published var currentWeight: Int = 85
    @Published var height: Int = 175
    
    // Goals & Activity
    @Published var goal: WeightGoal = .maintain
    var activityLevel: ActivityLevel = .moderatelyActive
    
    // Onboarding
    @Published var isOnboardingComplete: Bool = false

    // Macro goals
    @Published var calorieGoal: Int = 2280
    @Published var proteinGoal: Int = 185
    @Published var carbGoal: Int = 242
    @Published var fatGoal: Int = 63
    @Published var sugarGoal: Int = 25
    @Published var calciumGoal: Int = 1000

    // Cache for age calculation
    private var _cachedAge: Int?
    
    // Optimized age calculation with caching
    var age: Int {
        if let cached = _cachedAge {
            return cached
        }
        
        let comps = dob.split(separator: "/")
        guard comps.count == 3,
            let day = Int(comps[0]), let month = Int(comps[1]), let year = Int(comps[2]) else { 
            _cachedAge = 22
            return 22 
        }
        
        let calendar = Calendar.current
        let birthDate = calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? Date()
        let ageComponents = calendar.dateComponents([.year], from: birthDate, to: Date())
        let calculatedAge = ageComponents.year ?? 0
        
        _cachedAge = calculatedAge
        return calculatedAge
    }
    
    // Method to manually clear age cache if needed
    func clearAgeCache() {
        _cachedAge = nil
    }
}


//enum WeightGoal: String, CaseIterable, Codable {
//    case gain, maintain, lose
//}

enum WeightGoal: String, CaseIterable, Codable {
    case gain = "Gain Weight"
    case maintain = "Maintain Weight"
    case lose = "Lose Weight"
    case muscle = "Build Muscle"
    
    var icon: String {
        switch self {
        case .lose: return "minus.circle.fill"
        case .gain: return "plus.circle.fill"
        case .maintain: return "equal.circle.fill"
        case .muscle: return "figure.strengthtraining.traditional"
        }
    }

    var color: Color {
        switch self {
        case .lose: return .red
        case .gain: return .blue
        case .maintain: return .green
        case .muscle: return .orange
        }
    }
}

enum ActivityLevel: Double, CaseIterable, Codable {
    case sedentary = 1.2
    case lightlyActive = 1.375
    case moderatelyActive = 1.55
    case veryActive = 1.725
    case extraActive = 1.9

    var label: String {
        switch self {
        case .sedentary: return "Sedentary"
        case .lightlyActive: return "Lightly Active"
        case .moderatelyActive: return "Moderately Active"
        case .veryActive: return "Very Active"
        case .extraActive: return "Extra Active"
        }
    }
}
