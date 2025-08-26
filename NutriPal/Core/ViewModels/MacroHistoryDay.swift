import Foundation

struct MacroHistoryDay: Identifiable {
    let id = UUID()
    let date: Date
    let calories: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    let sugar: Double
    let sodium: Double
    let calcium: Double
}

class IntakeHistoryViewModel: ObservableObject {
    @Published var history: [MacroHistoryDay] = []
    
    // Cache to avoid recalculating the same data
    private var lastProcessedFoods: [LoggedFood] = []
    
    func load(from loggedFoods: [LoggedFood]) {
        // Skip processing if data hasn't changed
        if loggedFoods.elementsEqual(lastProcessedFoods, by: { $0.id == $1.id }) {
            return
        }
        
        lastProcessedFoods = loggedFoods
        
        // Group foods by date more efficiently
        let grouped = Dictionary(grouping: loggedFoods) { food in
            Calendar.current.startOfDay(for: food.date)
        }
        
        // Process grouped data with better performance
        history = grouped.compactMap { (date, foods) in
            guard !foods.isEmpty else { return nil }
            
            // Calculate totals in a single pass
            var totals = (calories: 0.0, protein: 0.0, carbs: 0.0, fat: 0.0, sugar: 0.0, sodium: 0.0, calcium: 0.0)
            
            for food in foods {
                let multiplier = Double(food.servings)
                totals.calories += food.food.calories * multiplier
                totals.protein += food.food.protein * multiplier
                totals.carbs += food.food.carbs * multiplier
                totals.fat += food.food.fats * multiplier  // Fixed: use 'fats' instead of 'fat'
                totals.sugar += food.food.sugar * multiplier
                totals.sodium += food.food.sodium * multiplier
                totals.calcium += food.food.calcium * multiplier
            }
            
            return MacroHistoryDay(
                date: date,
                calories: totals.calories,
                protein: totals.protein,
                carbs: totals.carbs,
                fat: totals.fat,
                sugar: totals.sugar,
                sodium: totals.sodium,
                calcium: totals.calcium
            )
        }.sorted { $0.date > $1.date } // Sort by date descending
    }
}

