import SwiftUI

struct ConfettiPiece: Identifiable {
    let id = UUID()
    let color: Color
    let startX: CGFloat
    let driftX: CGFloat
    let size: CGFloat
    let rotation: Double
    let delay: Double
    let isCircle: Bool
}

struct ConfettiOverlayView: View {
    @State private var animate = false

    private let pieces: [ConfettiPiece] = {
        let colors: [Color] = [
            Color(red: 1.00, green: 0.34, blue: 0.44),
            Color(red: 0.25, green: 0.62, blue: 1.00),
            Color(red: 0.16, green: 0.84, blue: 0.58),
            Color(red: 1.00, green: 0.78, blue: 0.18),
            Color(red: 0.68, green: 0.38, blue: 0.98),
            Color(red: 1.00, green: 0.52, blue: 0.22)
        ]
        return (0..<42).map { index in
            ConfettiPiece(
                color: colors[index % colors.count],
                startX: CGFloat.random(in: -0.45...0.45),
                driftX: CGFloat.random(in: -90...90),
                size: CGFloat.random(in: 7...13),
                rotation: Double.random(in: 220...720),
                delay: Double.random(in: 0...0.22),
                isCircle: index % 3 == 0
            )
        }
    }()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { piece in
                    Group {
                        if piece.isCircle {
                            Circle()
                                .fill(piece.color)
                                .frame(width: piece.size, height: piece.size)
                        } else {
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(piece.color)
                                .frame(width: piece.size, height: piece.size * 0.55)
                        }
                    }
                    .position(
                        x: geo.size.width * 0.5 + (piece.startX * geo.size.width) + (animate ? piece.driftX : 0),
                        y: animate ? geo.size.height * 0.95 : -24
                    )
                    .rotationEffect(.degrees(animate ? piece.rotation : 0))
                    .rotation3DEffect(.degrees(animate ? 540 : 0), axis: (x: 1, y: 0.4, z: 0))
                    .opacity(animate ? 0.0 : 1.0)
                    .animation(
                        .easeOut(duration: 1.35).delay(piece.delay),
                        value: animate
                    )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            animate = true
        }
    }
}
