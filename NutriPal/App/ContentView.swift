import SwiftUI

struct ContentView: View {
    @EnvironmentObject var profile: UserProfile
    @EnvironmentObject var mealLogVM: MealLogViewModel
    @EnvironmentObject var dashboardVM: MacroDashboardViewModel
    @EnvironmentObject var userVM: UserProfileViewModel
    @EnvironmentObject var historyVM: IntakeHistoryViewModel
    @EnvironmentObject var persistenceManager: PersistenceManager

    var body: some View {
        Group {
            if profile.isOnboardingComplete {
                // Main app with tab navigation
                TabView {
                    NavigationStack {
                        MacroDashboardView(dashboardVM: dashboardVM)
                    }
                    .tabItem {
                        Label("Dashboard", systemImage: "house")
                    }
                    
                    NavigationStack {
                        MealLogView()
                    }
                    .tabItem {
                        Label("Meal Log", systemImage: "fork.knife")
                    }
                    
                    NavigationStack {
                        FoodSearchView()
                    }
                    .tabItem {
                        Label("Search", systemImage: "magnifyingglass")
                    }

                    NavigationStack {
                        HistoryView()
                    }
                    .tabItem {
                        Label("History", systemImage: "calendar")
                    }
                    
                    NavigationStack {
                        SettingsView()
                    }
                    .tabItem {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
                .onChange(of: mealLogVM.loggedFoods) { oldValue, newLoggedFoods in
                    // Only update history when logged foods actually change
                    historyVM.load(from: newLoggedFoods)
                }
                .tint(Theme.primaryBlue)
                .transition(.move(edge: .bottom))
            } else {
                // Onboarding flow
                OnboardingFlow()
            }
        }
    }
}
