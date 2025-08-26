import SwiftUI

@main
struct NutriPalApp: App {
    @StateObject private var profile = UserProfile()
    @StateObject private var persistenceManager = PersistenceManager.shared
    
    // Create ViewModels using the shared profile instance
    @StateObject private var mealLogVM = MealLogViewModel()
    private var dashboardVM: MacroDashboardViewModel { MacroDashboardViewModel(userProfile: profile) }
    @StateObject private var userVM = UserProfileViewModel()
    @StateObject private var historyVM = IntakeHistoryViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(profile)
                .environmentObject(mealLogVM)
                .environmentObject(dashboardVM)
                .environmentObject(userVM)
                .environmentObject(historyVM)
                .environmentObject(persistenceManager)
                .onAppear {
                    loadInitialData()
                }
        }
    }
    
    private func loadInitialData() {
        // Load data once at app startup
        mealLogVM.load()
        historyVM.load(from: mealLogVM.loggedFoods)
    }
}
