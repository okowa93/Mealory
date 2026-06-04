import SwiftUI

enum MealoryTheme: String, CaseIterable, Identifiable {
    case red
    case orange
    case beige
    case mint
    case purple

    var id: String { rawValue }

    var label: String {
        switch self {
        case .red:
            return "赤"
        case .orange:
            return "オレンジ"
        case .beige:
            return "ベージュ"
        case .mint:
            return "ミント"
        case .purple:
            return "パープル"
        }
    }

    var color: Color {
        switch self {
        case .red:
            return Color(red: 0.80, green: 0.10, blue: 0.08)
        case .orange:
            return Color(red: 0.94, green: 0.48, blue: 0.20)
        case .beige:
            return Color(red: 0.76, green: 0.62, blue: 0.44)
        case .mint:
            return Color(red: 0.42, green: 0.68, blue: 0.58)
        case .purple:
            return Color(red: 0.45, green: 0.44, blue: 0.68)
        }
    }

    static func from(_ name: String) -> MealoryTheme {
        MealoryTheme(rawValue: name) ?? .red
    }
}

extension Color {
    static let mealoryInk = Color(red: 0.07, green: 0.07, blue: 0.07)
    static let mealoryRed = Color(red: 0.78, green: 0.07, blue: 0.06)
    static let mealorySoftRed = Color(red: 0.96, green: 0.40, blue: 0.36)
    static let mealoryPaper = Color(red: 0.985, green: 0.98, blue: 0.965)
    static let mealoryLine = Color.black.opacity(0.08)
}
