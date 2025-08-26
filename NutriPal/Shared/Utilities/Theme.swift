import SwiftUI

struct Theme {
    static let primaryBlue = Color(hex: "#2a477a")
    static let errorRed = Color(hex: "#eb5649")
    static let infoBlue = Color(hex: "#6bc9ed")
    static let warningYellow = Color(hex: "#f1c861")
    
    struct Nutrition {
        static let fat = Theme.errorRed
        static let carbs = Theme.infoBlue
        static let protein = Theme.warningYellow
    }
}
