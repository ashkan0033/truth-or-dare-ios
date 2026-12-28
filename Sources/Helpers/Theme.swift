import SwiftUI

enum AppTheme {
    static let playerColors: [Color] = [
        Color(red: 0.96, green: 0.34, blue: 0.42),
        Color(red: 0.25, green: 0.56, blue: 0.98),
        Color(red: 0.16, green: 0.78, blue: 0.56),
        Color(red: 0.98, green: 0.64, blue: 0.15),
        Color(red: 0.64, green: 0.35, blue: 0.96),
        Color(red: 0.08, green: 0.74, blue: 0.85),
        Color(red: 0.95, green: 0.36, blue: 0.72),
        Color(red: 0.46, green: 0.76, blue: 0.20),
        Color(red: 0.98, green: 0.48, blue: 0.24),
        Color(red: 0.38, green: 0.42, blue: 0.95),
        Color(red: 0.14, green: 0.66, blue: 0.68),
        Color(red: 0.88, green: 0.28, blue: 0.54)
    ]

    static func playerColor(at index: Int) -> Color {
        guard !playerColors.isEmpty else { return .accentColor }
        let safeIndex = abs(index) % playerColors.count
        return playerColors[safeIndex]
    }

    static func gradient(for category: CardCategory) -> LinearGradient {
        switch category {
        case .friendly:
            return LinearGradient(
                colors: [Color(red: 0.26, green: 0.52, blue: 0.98), Color(red: 0.45, green: 0.30, blue: 0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .family:
            return LinearGradient(
                colors: [Color(red: 0.14, green: 0.76, blue: 0.54), Color(red: 0.10, green: 0.58, blue: 0.78)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .funny:
            return LinearGradient(
                colors: [Color(red: 0.99, green: 0.56, blue: 0.18), Color(red: 0.96, green: 0.28, blue: 0.46)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    static func gradient(for type: CardType) -> LinearGradient {
        switch type {
        case .truth:
            return LinearGradient(
                colors: [Color(red: 0.16, green: 0.58, blue: 0.98), Color(red: 0.38, green: 0.32, blue: 0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .dare:
            return LinearGradient(
                colors: [Color(red: 0.98, green: 0.35, blue: 0.32), Color(red: 0.94, green: 0.20, blue: 0.62)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    static func accentColor(for type: CardType) -> Color {
        switch type {
        case .truth: return Color(red: 0.22, green: 0.50, blue: 0.98)
        case .dare: return Color(red: 0.96, green: 0.30, blue: 0.42)
        }
    }
}
