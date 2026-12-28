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
    let onSpinTap: () -> Void

    var body: some View {
        ZStack {
            // Outer glow ring
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [.pink, .orange, .purple, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 6
                )
                .frame(width: 288, height: 288)
                .shadow(color: Color.purple.opacity(0.25), radius: 14, y: 6)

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
                        .stroke(Color.white.opacity(0.75), lineWidth: 2)

                        Text(shortName(player.name))
                            .font(.system(size: labelFontSize, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
                            .lineLimit(1)
                            .frame(width: 82)
                            .offset(x: 84)
                            .rotationEffect(.degrees(mid))
                    }
                }
            }
            .frame(width: 274, height: 274)
            .clipShape(Circle())
            .rotationEffect(.degrees(rotationDegrees))

            // Top pointer arrow
            VStack {
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.primary)
                    .shadow(color: .white.opacity(0.8), radius: 3)
                    .offset(y: -14)
                Spacer()
            }
            .frame(height: 306)
            .allowsHitTesting(false)

            // Center spin button
            Button(action: onSpinTap) {
                ZStack {
                    Circle()
                        .fill(Color(.systemBackground))
                        .frame(width: 74, height: 74)
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 3)

                    Circle()
                        .fill(AppTheme.gradient(for: .funny))
                        .frame(width: 62, height: 62)

                    VStack(spacing: 1) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 16, weight: .bold))
                        Text(isSpinning ? "..." : "بچرخون")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(.white)
                }
            }
            .disabled(isSpinning || players.count < GameStore.minPlayers)
            .scaleEffect(isSpinning ? 0.94 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isSpinning)
        }
        .frame(width: 306, height: 306)
    }

    private var labelFontSize: CGFloat {
        if players.count >= 10 { return 11 }
        if players.count >= 7 { return 12 }
        return 14
    }

    private func shortName(_ name: String) -> String {
        if name.count <= 9 { return name }
        return String(name.prefix(8)) + "…"
    }
}
