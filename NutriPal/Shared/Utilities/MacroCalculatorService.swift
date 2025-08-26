import Foundation

struct MacroBreakdown {
    let calories: Int
    let proteinGrams: Int
    let fatGrams: Int
    let carbGrams: Int
    let sugarLimitGrams: Int
    let calciumMg: Int
}

struct MacroCalculatorService {
    
    static func recommendedSugarLimit(gender: Gender) -> Int {
        return gender == .male ? 36 : 25 // in grams
    }
    
    static func recommendedCalciumIntake(age: Int) -> Int {
        switch age {
        case ..<19:
            return 1300
        case 19...50:
            return 1000
        default:
            return 1200
        }
    }
    
    static func calculateMacros(
        weightKg: Int,
        heightCm: Int,
        age: Int,
        gender: Gender,
        activityLevel: Double = 1.55, // Moderately active
        goal: String = "maintain"
    ) -> MacroBreakdown {
        
        let bmr: Double
        switch gender {
        case .male:
            bmr = 10 * Double(weightKg) + 6.25 * Double(heightCm) - 5 * Double(age) + 5
        case .female:
            bmr = 10 * Double(weightKg) + 6.25 * Double(heightCm) - 5 * Double(age) - 161
        }
        
        var tdee = bmr * activityLevel
        
        switch goal.lowercased() {
        case "cut":
            tdee *= 0.8
        case "bulk":
            tdee *= 1.1
        default:
            break
        }
        
        let proteinGrams = Int(weightKg * 2)
        let proteinCalories = Double(proteinGrams) * 4
        let fatGrams = Int(Double(weightKg) * 0.9)
        let fatCalories = Double(fatGrams) * 9
        let remainingCalories = tdee - proteinCalories - fatCalories
        let carbGrams = Int(remainingCalories / 4)
        let sugarLimit = recommendedSugarLimit(gender: gender)
        let calcium = recommendedCalciumIntake(age: age)
        
        return MacroBreakdown(
            calories: Int(tdee.rounded()),
            proteinGrams: proteinGrams,
            fatGrams: fatGrams,
            carbGrams: carbGrams,
            sugarLimitGrams: sugarLimit,
            calciumMg: calcium
        )
    }
}
