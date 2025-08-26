import Foundation

class MealLogViewModel: ObservableObject {
    @Published var loggedFoods: [LoggedFood] = []
    private let persistenceManager = PersistenceManager.shared
    
    // Cache for efficient date-based filtering
    private var dateCache: [Date: [LoggedFood]] = [:]
    private var mealTypeCache: [Date: [MealType: [LoggedFood]]] = [:]
    
    func logFood(_ food: FoodItem, to mealType: MealType, on date: Date = Date(), servings: Int = 1) {
        let entry = LoggedFood(food: food, mealType: mealType, date: date, servings: servings)
        loggedFoods.append(entry)
        persistenceManager.saveLoggedFoods(loggedFoods)
        
        // Update caches
        invalidateCaches()
    }
    
    func foods(for meal: MealType, on date: Date) -> [LoggedFood] {
        let day = Calendar.current.startOfDay(for: date)
        
        // Use cache if available
        if let cachedMeals = mealTypeCache[day]?[meal] {
            return cachedMeals
        }
        
        let filtered = loggedFoods.filter { $0.mealType == meal && $0.date == day }
        
        // Update cache
        if mealTypeCache[day] == nil {
            mealTypeCache[day] = [:]
        }
        mealTypeCache[day]?[meal] = filtered
        
        return filtered
    }
    
    func foods(on date: Date) -> [LoggedFood] {
        let day = Calendar.current.startOfDay(for: date)
        
        // Use cache if available
        if let cached = dateCache[day] {
            return cached
        }
        
        let filtered = loggedFoods.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }
        dateCache[day] = filtered
        
        return filtered
    }
    
    func load() {
        loggedFoods = persistenceManager.loadLoggedFoods()
        invalidateCaches()
    }
    
    private func invalidateCaches() {
        dateCache.removeAll()
        mealTypeCache.removeAll()
    }
    
    func remove(loggedFood: LoggedFood) {
        if let idx = loggedFoods.firstIndex(where: { $0.id == loggedFood.id }) {
            loggedFoods.remove(at: idx)
            persistenceManager.saveLoggedFoods(loggedFoods)
            invalidateCaches()
        }
    }
}
