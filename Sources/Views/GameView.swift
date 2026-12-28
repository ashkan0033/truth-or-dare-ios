import SwiftUI

struct GameView: View {
    @EnvironmentObject private var store: GameStore

    @State private var wheelRotation: Double = 0
    @State private var isSpinning = false
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundGradient
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        categorySelector

                        SpinWheelView(
                            players: store.players,
                            rotationDegrees: wheelRotation,
                            isSpinning: isSpinning,
                            onSpinTap: spinWheel
                        )
                        .padding(.top, 4)

                        selectedPlayerCard

                        if let notice = store.deckResetNotice {
                            Text(notice)
                                .font(.caption.bold())
                                .foregroundColor(.orange)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.orange.opacity(0.14))
                                .clipShape(Capsule())
                                .transition(.opacity)
                        }

                        choiceButtons
                    }
                    .padding()
                }

                if let card = store.activeCard, let player = store.selectedPlayer {
                    CardOverlayView(
                        card: card,
                        playerName: player.name,
                        onComplete: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                store.completeActiveCard()
                            }
                        },
                        onSkip: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                store.skipActiveCard()
                            }
                        }
                    )
                    .zIndex(10)
                }
            }
            .navigationTitle("جرئت یا حقیقت")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showResetAlert = true
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .accessibilityLabel("شروع دوباره امتیازها")
                }
            }
            .alert("شروع دوباره بازی؟", isPresented: $showResetAlert) {
                Button("صفر کردن امتیازها", role: .destructive) {
                    store.resetScores()
                }
                Button("لغو", role: .cancel) {}
            } message: {
                Text("امتیاز همه بازیکنان صفر می‌شه ولی اسامی و کارت‌های خودت می‌مونه.")
            }
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(.systemBackground),
                Color(.secondarySystemBackground)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(CardCategory.allCases) { category in
                    let isSelected = store.selectedCategory == category
                    Button {
                        HapticManager.selection()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                            store.selectedCategory = category
                            store.deckResetNotice = nil
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: category.systemImage)
                                .font(.subheadline)
                            Text(category.title)
                                .font(.subheadline.bold())
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            isSelected
                            ? AnyShapeStyle(AppTheme.gradient(for: category))
                            : AnyShapeStyle(Color(.tertiarySystemFill))
                        )
                        .foregroundColor(isSelected ? .white : .primary)
                        .clipShape(Capsule())
                        .shadow(color: isSelected ? Color.black.opacity(0.14) : .clear, radius: 6, y: 3)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var selectedPlayerCard: some View {
        Group {
            if let player = store.selectedPlayer {
                HStack(spacing: 12) {
                    Circle()
                        .fill(AppTheme.playerColor(at: player.colorIndex))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Text(String(player.name.prefix(1)))
                                .font(.headline.bold())
                                .foregroundColor(.white)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("نوبت \(player.name)")
                            .font(.headline)
                        Text("امتیاز فعلی: \(player.score)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Text("حالا انتخاب کن!")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(AppTheme.playerColor(at: player.colorIndex).opacity(0.16))
                        .foregroundColor(AppTheme.playerColor(at: player.colorIndex))
                        .clipShape(Capsule())
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "hand.tap.fill")
                        .foregroundColor(.orange)
                    Text("دکمه «بچرخون» وسط گردونه رو بزن تا نوبت بعدی مشخص بشه!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }

    private var choiceButtons: some View {
        let canChoose = store.selectedPlayer != nil && !isSpinning
        let truthsLeft = store.remainingCount(for: store.selectedCategory, type: .truth)
        let daresLeft = store.remainingCount(for: store.selectedCategory, type: .dare)

        return HStack(spacing: 14) {
            Button {
                store.drawCard(type: .truth)
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: CardType.truth.systemImage)
                        .font(.title2.bold())
                    Text("حقیقت")
                        .font(.title3.bold())
                    Text("\(truthsLeft) کارت باقی‌مانده")
                        .font(.caption2)
                        .opacity(0.88)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(AppTheme.gradient(for: .truth))
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .opacity(canChoose ? 1.0 : 0.45)
                .shadow(color: canChoose ? Color.blue.opacity(0.32) : .clear, radius: 10, y: 5)
            }
            .disabled(!canChoose)

            Button {
                store.drawCard(type: .dare)
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: CardType.dare.systemImage)
                        .font(.title2.bold())
                    Text("جرئت")
                        .font(.title3.bold())
                    Text("\(daresLeft) کارت باقی‌مانده")
                        .font(.caption2)
                        .opacity(0.88)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(AppTheme.gradient(for: .dare))
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .opacity(canChoose ? 1.0 : 0.45)
                .shadow(color: canChoose ? Color.pink.opacity(0.32) : .clear, radius: 10, y: 5)
            }
            .disabled(!canChoose)
        }
    }

    private func spinWheel() {
        guard store.canSpin, !isSpinning else { return }

        isSpinning = true
        store.deckResetNotice = nil
        HapticManager.impact(.medium)

        let count = store.players.count
        let targetIndex = Int.random(in: 0..<count)
        let sliceAngle = 360.0 / Double(count)
        let desiredCenterOffset = Double(targetIndex) * sliceAngle + sliceAngle / 2.0
        let targetRemainder = (360.0 - desiredCenterOffset).truncatingRemainder(dividingBy: 360.0)
        let normalizedTarget = targetRemainder < 0 ? targetRemainder + 360.0 : targetRemainder

        let currentMod = wheelRotation.truncatingRemainder(dividingBy: 360.0)
        let normalizedCurrent = currentMod < 0 ? currentMod + 360.0 : currentMod
        var delta = normalizedTarget - normalizedCurrent
        if delta < 0 { delta += 360.0 }

        let extraSpins = Double(Int.random(in: 5...7)) * 360.0
        let finalRotation = wheelRotation + extraSpins + delta

        withAnimation(.timingCurve(0.14, 0.85, 0.22, 1.0, duration: 3.1)) {
            wheelRotation = finalRotation
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.15) {
            isSpinning = false
            if targetIndex < store.players.count {
                store.selectedPlayerID = store.players[targetIndex].id
            }
            HapticManager.notification(.success)
        }
    }
}
