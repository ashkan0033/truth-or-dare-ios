import SwiftUI

struct CardOverlayView: View {
    let card: GameCard
    let playerName: String
    let onComplete: () -> Void
    let onSkip: () -> Void

    @State private var appeared = false
    @State private var flipped = false

    var body: some View {
        ZStack {
            Color.black.opacity(appeared ? 0.58 : 0.0)
                .ignoresSafeArea()
                .animation(.easeOut(duration: 0.25), value: appeared)

            ZStack {
                // Back face (shown first, then flips away)
                cardBack
                    .opacity(flipped ? 0 : 1)
                    .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))

                // Front face (question / dare)
                cardFront
                    .opacity(flipped ? 1 : 0)
                    .rotation3DEffect(.degrees(flipped ? 0 : -180), axis: (x: 0, y: 1, z: 0))
            }
            .padding(.horizontal, 22)
            .scaleEffect(appeared ? 1.0 : 0.72)
            .opacity(appeared ? 1.0 : 0.0)
            .animation(.spring(response: 0.42, dampingFraction: 0.74), value: appeared)
            .animation(.spring(response: 0.58, dampingFraction: 0.76), value: flipped)
        }
        .onAppear {
            appeared = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                flipped = true
                HapticManager.impact(.medium)
            }
        }
    }

    private var cardBack: some View {
        VStack(spacing: 18) {
            Image(systemName: card.type.systemImage)
                .font(.system(size: 54, weight: .bold))
                .foregroundColor(.white)
                .padding(24)
                .background(Color.white.opacity(0.20))
                .clipShape(Circle())

            Text(card.type.title)
                .font(.largeTitle.weight(.heavy))
                .foregroundColor(.white)

            Text("آماده‌ای؟")
                .font(.headline)
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(24)
        .frame(maxWidth: 360, minHeight: 375)
        .background(AppTheme.gradient(for: card.type))
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color.white.opacity(0.35), lineWidth: 2)
        )
        .shadow(color: .black.opacity(0.36), radius: 26, y: 12)
    }

    private var cardFront: some View {
        VStack(spacing: 18) {
            HStack {
                Label(card.type.title, systemImage: card.type.systemImage)
                    .font(.subheadline.bold())
                    .padding(.horizontal, 13)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.24))
                    .foregroundColor(.white)
                    .clipShape(Capsule())

                Spacer()

                Text(card.category.title)
                    .font(.caption.bold())
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Color.black.opacity(0.20))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }

            Text("نوبت \(playerName)")
                .font(.headline)
                .foregroundColor(.white.opacity(0.94))

            Spacer(minLength: 8)

            Text(card.text)
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)
                .lineSpacing(8)
                .foregroundColor(.white)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 6)

            Spacer(minLength: 8)

            if card.isCustom {
                Label("کارت سفارشی شما", systemImage: "star.fill")
                    .font(.caption2.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.18))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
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
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                }
                .buttonStyle(PartyButtonStyle())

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
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .shadow(color: .black.opacity(0.14), radius: 6, y: 3)
                }
                .buttonStyle(PartyButtonStyle())
            }
        }
        .padding(24)
        .frame(maxWidth: 360, minHeight: 375)
        .background(AppTheme.gradient(for: card.type))
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color.white.opacity(0.32), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.36), radius: 26, y: 12)
    }
}
