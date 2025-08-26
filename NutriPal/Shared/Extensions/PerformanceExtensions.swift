import Foundation

extension Array where Element == LoggedFood {
    /// Efficiently calculate total macros for a collection of logged foods
    func totalMacros() -> (calories: Double, protein: Double, carbs: Double, fat: Double, sugar: Double, sodium: Double, calcium: Double) {
        var totals = (calories: 0.0, protein: 0.0, carbs: 0.0, fat: 0.0, sugar: 0.0, sodium: 0.0, calcium: 0.0)
        
        for food in self {
            let multiplier = Double(food.servings)
            totals.calories += food.food.calories * multiplier
            totals.protein += food.food.protein * multiplier
            totals.carbs += food.food.carbs * multiplier
            totals.fat += food.food.fats * multiplier  // Fixed: use 'fats' instead of 'fat'
            totals.sugar += food.food.sugar * multiplier
            totals.sodium += food.food.sodium * multiplier
            totals.calcium += food.food.calcium * multiplier
        }
        
        return totals
    }
}

extension Calendar {
    /// Cache for common calendar calculations
    private static var cachedStartOfDay: [Date: Date] = [:]
    
    func cachedStartOfDay(for date: Date) -> Date {
        if let cached = Calendar.cachedStartOfDay[date] {
            return cached
        }
        
        let start = self.startOfDay(for: date)
        Calendar.cachedStartOfDay[date] = start
        return start
    }
    
    static func clearStartOfDayCache() {
        cachedStartOfDay.removeAll()
    }
}

extension Double {
    /// Round to specified decimal places for cleaner display
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

extension Collection where Element: Equatable {
    /// More efficient comparison for arrays by checking count first
    func elementsEqual<T: Collection>(_ other: T, by comparison: (Element, T.Element) -> Bool) -> Bool where T.Element: Equatable {
        guard self.count == other.count else { return false }
        return zip(self, other).allSatisfy(comparison)
    }
}
