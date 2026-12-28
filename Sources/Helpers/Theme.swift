import SwiftUI

enum AppTheme {
    static let brandAccent = Color(red: 0.96, green: 0.28, blue: 0.48)

    static let truthPrimary = Color(red: 0.14, green: 0.52, blue: 0.98)
    static let truthSecondary = Color(red: 0.40, green: 0.26, blue: 0.94)

    static let darePrimary = Color(red: 0.99, green: 0.34, blue: 0.24)
    static let dareSecondary = Color(red: 0.92, green: 0.18, blue: 0.56)

    static let playerColors: [Color] = [
        Color(red: 0.96, green: 0.32, blue: 0.44),
        Color(red: 0.22, green: 0.54, blue: 0.98),
        Color(red: 0.14, green: 0.78, blue: 0.54),
        Color(red: 0.98, green: 0.64, blue: 0.14),
        Color(red: 0.62, green: 0.34, blue: 0.96),
        Color(red: 0.06, green: 0.74, blue: 0.86),
        Color(red: 0.94, green: 0.34, blue: 0.72),
        Color(red: 0.44, green: 0.76, blue: 0.20),
        Color(red: 0.98, green: 0.46, blue: 0.22),
        Color(red: 0.36, green: 0.40, blue: 0.95),
        Color(red: 0.12, green: 0.64, blue: 0.68),
        Color(red: 0.88, green: 0.26, blue: 0.52)
    ]

    static func playerColor(at index: Int) -> Color {
        guard !playerColors.isEmpty else { return brandAccent }
        let safeIndex = abs(index) % playerColors.count
        return playerColors[safeIndex]
    }

    static func partyBackground(for colorScheme: ColorScheme) -> LinearGradient {
        if colorScheme == .dark {
            return LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.06, blue: 0.16),
                    Color(red: 0.13, green: 0.08, blue: 0.24),
                    Color(red: 0.07, green: 0.09, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.95, blue: 1.00),
                    Color(red: 0.94, green: 0.96, blue: 1.00),
                    Color(red: 1.00, green: 0.94, blue: 0.96)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    static func gradient(for category: CardCategory) -> LinearGradient {
        switch category {
        case .friendly:
            return LinearGradient(
                colors: [Color(red: 0.22, green: 0.52, blue: 0.98), Color(red: 0.48, green: 0.28, blue: 0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .family:
            return LinearGradient(
                colors: [Color(red: 0.12, green: 0.78, blue: 0.54), Color(red: 0.08, green: 0.56, blue: 0.80)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .funny:
            return LinearGradient(
                colors: [Color(red: 1.00, green: 0.54, blue: 0.16), Color(red: 0.96, green: 0.24, blue: 0.48)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    static func gradient(for type: CardType) -> LinearGradient {
        switch type {
        case .truth:
            return LinearGradient(
                colors: [truthPrimary, truthSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .dare:
            return LinearGradient(
                colors: [darePrimary, dareSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    static func accentColor(for type: CardType) -> Color {
        switch type {
        case .truth: return truthPrimary
        case .dare: return darePrimary
        }
    }

    static func cardSurface(for colorScheme: ColorScheme) -> Color {
        if colorScheme == .dark {
            return Color.white.opacity(0.08)
        }
        return Color.white.opacity(0.88)
    }

    static func cardBorder(for colorScheme: ColorScheme) -> Color {
        if colorScheme == .dark {
            return Color.white.opacity(0.14)
        }
        return Color.black.opacity(0.06)
    }
}

struct PartyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .brightness(configuration.isPressed ? -0.04 : 0.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct PartyCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppTheme.cardSurface(for: colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppTheme.cardBorder(for: colorScheme), lineWidth: 1)
            )
            .shadow(
                color: colorScheme == .dark ? Color.black.opacity(0.32) : Color.purple.opacity(0.08),
                radius: 12,
                y: 5
            )
    }
}

extension View {
    func partyCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(PartyCardModifier(cornerRadius: cornerRadius))
    }
}
