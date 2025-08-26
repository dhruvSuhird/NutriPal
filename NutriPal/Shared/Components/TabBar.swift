import SwiftUI

// MARK: - Tab Data Model
enum Tab: String, CaseIterable {
    case home = "Home"
    case search = "Search"
    case stats = "Stats"
    case favorites = "Favorites"
    case profile = "Profile"
    
    var icon: String {
        switch self {
        case .home:
            return "house"
        case .search:
            return "magnifyingglass"
        case .stats:
            return "chart.bar"
        case .favorites:
            return "heart"
        case .profile:
            return "person"
        }
    }
    
    var fillIcon: String {
        switch self {
        case .home:
            return "house.fill"
        case .search:
            return "magnifyingglass"
        case .stats:
            return "chart.bar.fill"
        case .favorites:
            return "heart.fill"
        case .profile:
            return "person.fill"
        }
    }
}

// MARK: - Custom Animated Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Tab
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                TabBarItem(
                    tab: tab,
                    isSelected: selectedTab == tab,
                    animation: animation
                ) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 34) // Account for safe area
    }
}

// MARK: - Tab Bar Item
struct TabBarItem: View {
    let tab: Tab
    let isSelected: Bool
    let animation: Namespace.ID
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image(systemName: isSelected ? tab.fillIcon : tab.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isSelected ? .white : .gray)
                
                if isSelected {
                    Text(tab.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .trailing)),
                            removal: .opacity.combined(with: .move(edge: .leading))
                        ))
                }
            }
            .padding(.horizontal, isSelected ? 16 : 12)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isSelected {
                        Capsule()
                            .fill(Color.blue)
                            .matchedGeometryEffect(id: "selectedTab", in: animation)
                    }
                }
            )
        }
        .buttonStyle(PlainButtonStyle())
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Demo Content View
struct TabBarDemoView: View {
    @State private var selectedTab: Tab = .home
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack {
                // Demo content area
                VStack(spacing: 20) {
                    Text("Custom Animated Tab Bar Demo")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    // Current tab indicator
                    VStack(spacing: 8) {
                        Image(systemName: selectedTab.fillIcon)
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text(selectedTab.rawValue)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Currently selected tab")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(30)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10)
                    )
                }
                .padding()
                
                Spacer()
                
                // Custom Tab Bar
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    TabBarDemoView()
}

