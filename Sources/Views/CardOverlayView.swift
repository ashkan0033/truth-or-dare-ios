import SwiftUI

struct CardOverlayView: View {
    let card: GameCard
    let playerName: String
    let onComplete: () -> Void
    let onSkip: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.opacity(appeared ? 0.55 : 0.0)
                .ignoresSafeArea()
                .animation(.easeOut(duration: 0.25), value: appeared)

            VStack(spacing: 20) {
                HStack {
                    Label(card.type.title, systemImage: card.type.systemImage)
                        .font(.subheadline.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.22))
                        .foregroundColor(.white)
                        .clipShape(Capsule())

                    Spacer()

                    Text(card.category.title)
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.18))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }

                Text("نوبت \(playerName)")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.92))

                Spacer(minLength: 10)

                Text(card.text)
                    .font(.title2.weight(.bold))
                    .multilineTextAlignment(.center)
                    .lineSpacing(8)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)

                Spacer(minLength: 10)

                if card.isCustom {
                    Label("کارت سفارشی شما", systemImage: "star.fill")
                        .font(.caption2.bold())
                        .foregroundColor(.white.opacity(0.85))
                }

                HStack(spacing: 12) {
                    Button(action: onSkip) {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark.circle.fill")
                            Text("رد کردم (-1)")
                                .font(.subheadline.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.black.opacity(0.28))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    Button(action: onComplete) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                            Text("انجام شد (+1)")
                                .font(.subheadline.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .foregroundColor(AppTheme.accentColor(for: card.type))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 360, minHeight: 370)
            .background(AppTheme.gradient(for: card.type))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.32), radius: 24, y: 12)
            .padding(.horizontal, 22)
            .scaleEffect(appeared ? 1.0 : 0.72)
            .opacity(appeared ? 1.0 : 0.0)
            .rotation3DEffect(.degrees(appeared ? 0 : 28), axis: (x: 0, y: 1, z: 0))
            .animation(.spring(response: 0.45, dampingFraction: 0.72), value: appeared)
        }
        .onAppear {
            appeared = true
        }
    }
}
