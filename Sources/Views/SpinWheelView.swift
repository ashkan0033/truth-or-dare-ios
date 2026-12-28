import SwiftUI

struct WheelSliceShape: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

struct SpinWheelView: View {
    let players: [Player]
    let rotationDegrees: Double
    let isSpinning: Bool
    var diameter: CGFloat = 276
    let onSpinTap: () -> Void

    @State private var pointerBounce = false

    var body: some View {
        let outerRingSize = diameter + 18
        let innerWheelSize = diameter
        let centerSize = max(62, diameter * 0.27)
        let labelOffset = diameter * 0.305
        let labelWidth = diameter * 0.30

        ZStack {
            // Soft radial glow behind wheel
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            AppTheme.brandAccent.opacity(0.28),
                            AppTheme.truthSecondary.opacity(0.10),
                            .clear
                        ],
                        center: .center,
                        startRadius: diameter * 0.35,
                        endRadius: diameter * 0.62
                    )
                )
                .frame(width: diameter + 52, height: diameter + 52)

            // Outer gradient border ring
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [.pink, .orange, .purple, .blue, .pink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 7
                )
                .frame(width: outerRingSize, height: outerRingSize)
                .shadow(color: Color.purple.opacity(0.28), radius: 14, y: 6)

            // Rotating wheel slices
            ZStack {
                ForEach(Array(players.enumerated()), id: \.element.id) { index, player in
                    let sliceAngle = 360.0 / Double(max(players.count, 1))
                    let start = Double(index) * sliceAngle - 90.0
                    let end = start + sliceAngle
                    let mid = start + sliceAngle / 2.0

                    ZStack {
                        WheelSliceShape(
                            startAngle: .degrees(start),
                            endAngle: .degrees(end)
                        )
                        .fill(AppTheme.playerColor(at: player.colorIndex))

                        WheelSliceShape(
                            startAngle: .degrees(start),
                            endAngle: .degrees(end)
                        )
                        .stroke(Color.white.opacity(0.72), lineWidth: 2)

                        Text(shortName(player.name))
                            .font(.system(size: labelFontSize, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.38), radius: 2, y: 1)
                            .lineLimit(1)
                            .frame(width: labelWidth)
                            .offset(x: labelOffset)
                            .rotationEffect(.degrees(mid))
                    }
                }

                // Subtle glossy sheen overlay
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(0.18), .clear],
                            center: .topLeading,
                            startRadius: 10,
                            endRadius: diameter * 0.72
                        )
                    )
                    .allowsHitTesting(false)
            }
            .frame(width: innerWheelSize, height: innerWheelSize)
            .clipShape(Circle())
            .rotationEffect(.degrees(rotationDegrees))

            // Top pointer arrow
            VStack {
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppTheme.brandAccent, .orange],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
                    .rotationEffect(.degrees(pointerBounce ? -9 : 0))
                    .offset(y: -12)
                Spacer()
            }
            .frame(height: outerRingSize + 18)
            .allowsHitTesting(false)

            // Center spin button
            Button(action: onSpinTap) {
                ZStack {
                    Circle()
                        .fill(Color(.systemBackground))
                        .frame(width: centerSize + 10, height: centerSize + 10)
                        .shadow(color: .black.opacity(0.24), radius: 9, y: 3)

                    Circle()
                        .fill(AppTheme.gradient(for: .funny))
                        .frame(width: centerSize, height: centerSize)

                    VStack(spacing: 2) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 16, weight: .bold))
                        Text(isSpinning ? "صبر..." : "بچرخون")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(.white)
                }
            }
            .buttonStyle(PartyButtonStyle())
            .disabled(isSpinning || players.count < GameStore.minPlayers)
            .scaleEffect(isSpinning ? 0.94 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isSpinning)
        }
        .frame(width: outerRingSize + 18, height: outerRingSize + 18)
        .onChange(of: isSpinning) { spinning in
            if spinning {
                withAnimation(.easeInOut(duration: 0.14).repeatCount(14, autoreverses: true)) {
                    pointerBounce = true
                }
            } else {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                    pointerBounce = false
                }
            }
        }
    }

    private var labelFontSize: CGFloat {
        let base: CGFloat = diameter < 250 ? 11 : 13
        if players.count >= 10 { return base - 2 }
        if players.count >= 7 { return base - 1 }
        return base
    }

    private func shortName(_ name: String) -> String {
        if name.count <= 9 { return name }
        return String(name.prefix(8)) + "…"
    }
}
