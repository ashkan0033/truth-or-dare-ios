import SwiftUI

struct GameView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var wheelRotation: Double = 0
    @State private var isSpinning = false
    @State private var showResetAlert = false
    @State private var confettiToken: UUID?

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let compact = geo.size.height < 640
                let wheelSize = min(geo.size.width - 78, compact ? 226 : 276)

                ZStack {
                    AppTheme.partyBackground(for: colorScheme)
                        .ignoresSafeArea()

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: compact ? 14 : 20) {
                            categorySelector

                            SpinWheelView(
                                players: store.players,
                                rotationDegrees: wheelRotation,
                                isSpinning: isSpinning,
                                diameter: wheelSize,
                                onSpinTap: spinWheel
                            )
                            .padding(.vertical, compact ? 0 : 4)

                            selectedPlayerCard

                            if let notice = store.deckResetNotice {
                                Label(notice, systemImage: "arrow.triangle.2.circlepath")
                                    .font(.caption.bold())
                                    .foregroundColor(.orange)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.orange.opacity(0.16))
                                    .clipShape(Capsule())
                                    .transition(.scale.combined(with: .opacity))
                            }

                            choiceButtons
                        }
                        .padding(.horizontal)
                        .padding(.vertical, compact ? 10 : 16)
                    }

                    if let card = store.activeCard, let player = store.selectedPlayer {
                        CardOverlayView(
                            card: card,
                            playerName: player.name,
                            onComplete: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    store.completeActiveCard()
                                }
                                triggerConfetti()
                            },
                            onSkip: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    store.skipActiveCard()
                                }
                            }
                        )
                        .zIndex(10)
                    }

                    if let token = confettiToken {
                        ConfettiOverlayView()
                            .id(token)
                            .zIndex(20)
                    }
                }
            }
            .navigationTitle("جرئت یا حقیقت")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showResetAlert = true
                    } label: {
                        Image(systemName: "arrow.counterclockwise.circle.fill")
                            .font(.title3)
                            .foregroundColor(AppTheme.brandAccent)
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
                            : AnyShapeStyle(AppTheme.cardSurface(for: colorScheme))
                        )
                        .foregroundColor(isSelected ? .white : .primary)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? Color.white.opacity(0.25) : AppTheme.cardBorder(for: colorScheme), lineWidth: 1)
                        )
                        .shadow(color: isSelected ? Color.purple.opacity(0.22) : .clear, radius: 6, y: 3)
                    }
                    .buttonStyle(PartyButtonStyle())
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }

    private var selectedPlayerCard: some View {
        Group {
            if let player = store.selectedPlayer {
                HStack(spacing: 12) {
                    Circle()
                        .fill(AppTheme.playerColor(at: player.colorIndex))
                        .frame(width: 46, height: 46)
                        .overlay(
                            Text(String(player.name.prefix(1)))
                                .font(.headline.bold())
                                .foregroundColor(.white)
                        )
                        .shadow(color: AppTheme.playerColor(at: player.colorIndex).opacity(0.4), radius: 6, y: 2)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("نوبت \(player.name)")
                            .font(.headline)
                        Text("امتیاز فعلی: \(player.score)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Text("انتخاب کن!")
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(AppTheme.playerColor(at: player.colorIndex).opacity(0.18))
                        .foregroundColor(AppTheme.playerColor(at: player.colorIndex))
                        .clipShape(Capsule())
                }
                .padding()
                .partyCard(cornerRadius: 20)
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .font(.title3)
                        .foregroundColor(AppTheme.brandAccent)
                    Text("دکمه «بچرخون» وسط گردونه رو بزن تا نوبت بعدی مشخص بشه!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .partyCard(cornerRadius: 20)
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
                        .font(.title3.weight(.heavy))
                    Text("\(truthsLeft) کارت باقی‌مانده")
                        .font(.caption2.bold())
                        .opacity(0.9)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(AppTheme.gradient(for: .truth))
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.white.opacity(0.24), lineWidth: 1)
                )
                .opacity(canChoose ? 1.0 : 0.45)
                .shadow(color: canChoose ? AppTheme.truthPrimary.opacity(0.38) : .clear, radius: 12, y: 6)
            }
            .buttonStyle(PartyButtonStyle())
            .disabled(!canChoose)

            Button {
                store.drawCard(type: .dare)
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: CardType.dare.systemImage)
                        .font(.title2.bold())
                    Text("جرئت")
                        .font(.title3.weight(.heavy))
                    Text("\(daresLeft) کارت باقی‌مانده")
                        .font(.caption2.bold())
                        .opacity(0.9)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(AppTheme.gradient(for: .dare))
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.white.opacity(0.24), lineWidth: 1)
                )
                .opacity(canChoose ? 1.0 : 0.45)
                .shadow(color: canChoose ? AppTheme.dareSecondary.opacity(0.38) : .clear, radius: 12, y: 6)
            }
            .buttonStyle(PartyButtonStyle())
            .disabled(!canChoose)
        }
    }

    private func triggerConfetti() {
        let token = UUID()
        confettiToken = token
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            if confettiToken == token {
                confettiToken = nil
            }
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

        let extraSpins = Double(Int.random(in: 6...8)) * 360.0
        let finalRotation = wheelRotation + extraSpins + delta

        withAnimation(.timingCurve(0.12, 0.88, 0.18, 1.0, duration: 3.2)) {
            wheelRotation = finalRotation
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.25) {
            isSpinning = false
            if targetIndex < store.players.count {
                store.selectedPlayerID = store.players[targetIndex].id
            }
            HapticManager.notification(.success)
        }
    }
}
