import Foundation

class PersistenceManager: ObservableObject {
    static let shared = PersistenceManager()
    private let foodsKey = "LoggedFoods"
    private let profileKey = "UserProfile"
    private let macroGoalKey = "MacroGoal"
    
    // Cache to avoid repeated UserDefaults access
    private var foodsCache: [LoggedFood]?
    private var macroGoalCache: MacroGoal?
    
    private init() {}
    
    func saveLoggedFoods(_ foods: [LoggedFood]) {
        do {
            let data = try JSONEncoder().encode(foods)
            UserDefaults.standard.set(data, forKey: foodsKey)
            foodsCache = foods // Update cache
        } catch {
            print("Failed to save logged foods: \(error)")
        }
    }
    
    func loadLoggedFoods() -> [LoggedFood] {
        // Return cached value if available
        if let cached = foodsCache {
            return cached
        }
        
        guard let data = UserDefaults.standard.data(forKey: foodsKey) else {
            foodsCache = []
            return []
        }
        
        do {
            let foods = try JSONDecoder().decode([LoggedFood].self, from: data)
            foodsCache = foods
            return foods
        } catch {
            print("Failed to load logged foods: \(error)")
            foodsCache = []
            return []
        }
    }
    
    func saveMacroGoal(_ goal: MacroGoal) {
        do {
            let data = try JSONEncoder().encode(goal)
            UserDefaults.standard.set(data, forKey: macroGoalKey)
            macroGoalCache = goal // Update cache
        } catch {
            print("Failed to save macro goal: \(error)")
        }
    }
    
    func loadMacroGoal() -> MacroGoal? {
        // Return cached value if available
        if let cached = macroGoalCache {
            return cached
        }
        
        guard let data = UserDefaults.standard.data(forKey: macroGoalKey) else {
            return nil
        }
        
        do {
            let goal = try JSONDecoder().decode(MacroGoal.self, from: data)
            macroGoalCache = goal
            return goal
        } catch {
            print("Failed to load macro goal: \(error)")
            return nil
        }
    }
    
    // Clear cache when needed
    func clearCache() {
        foodsCache = nil
        macroGoalCache = nil
    }
}
