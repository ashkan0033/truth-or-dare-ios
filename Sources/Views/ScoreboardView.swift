import SwiftUI

struct ScoreboardView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var showResetAlert = false

    private var hasLeaderWithScore: Bool {
        guard let first = store.sortedPlayers.first else { return false }
        return first.score > 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.partyBackground(for: colorScheme)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        if let leader = store.sortedPlayers.first, hasLeaderWithScore {
                            leaderBanner(player: leader)
                        } else {
                            emptyScoreBanner
                        }

                        ForEach(Array(store.sortedPlayers.enumerated()), id: \.element.id) { rank, player in
                            HStack(spacing: 14) {
                                rankBadge(rank: rank)

                                Circle()
                                    .fill(AppTheme.playerColor(at: player.colorIndex))
                                    .frame(width: 42, height: 42)
                                    .overlay(
                                        Text(String(player.name.prefix(1)))
                                            .font(.headline.bold())
                                            .foregroundColor(.white)
                                    )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(player.name)
                                        .font(.body.weight(.semibold))
                                    if rank == 0 && hasLeaderWithScore {
                                        Text("صدر جدول")
                                            .font(.caption2.bold())
                                            .foregroundColor(.orange)
                                    }
                                }

                                Spacer()

                                Text("\(player.score) امتیاز")
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(scoreColor(player.score).opacity(0.16))
                                    .foregroundColor(scoreColor(player.score))
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .partyCard(cornerRadius: 18)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(
                                        rank == 0 && hasLeaderWithScore
                                        ? Color.orange.opacity(0.55)
                                        : Color.clear,
                                        lineWidth: 1.5
                                    )
                            )
                        }

                        Button {
                            showResetAlert = true
                        } label: {
                            Label("صفر کردن همه امتیازها", systemImage: "arrow.counterclockwise")
                                .font(.subheadline.bold())
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.red.opacity(0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(PartyButtonStyle())
                        .padding(.top, 6)
                    }
                    .padding()
                }
            }
            .navigationTitle("جدول امتیازها")
            .alert("صفر کردن امتیازها؟", isPresented: $showResetAlert) {
                Button("بله، صفر کن", role: .destructive) {
                    store.resetScores()
                }
                Button("لغو", role: .cancel) {}
            } message: {
                Text("مطمئنی می‌خوای امتیاز همه بازیکنان صفر بشه؟")
            }
        }
    }

    private func leaderBanner(player: Player) -> some View {
        HStack(spacing: 14) {
            Text("👑")
                .font(.system(size: 40))

            VStack(alignment: .leading, spacing: 4) {
                Text("پیشتاز فعلی")
                    .font(.caption.bold())
                    .foregroundColor(.white.opacity(0.88))
                Text(player.name)
                    .font(.title2.weight(.heavy))
                    .foregroundColor(.white)
            }

            Spacer()

            VStack(spacing: 2) {
                Text("\(player.score)")
                    .font(.title.weight(.black))
                    .foregroundColor(.white)
                Text("امتیاز")
                    .font(.caption2.bold())
                    .foregroundColor(.white.opacity(0.88))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.22))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.99, green: 0.62, blue: 0.14),
                    Color(red: 0.96, green: 0.30, blue: 0.44)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.orange.opacity(0.32), radius: 14, y: 6)
    }

    private var emptyScoreBanner: some View {
        VStack(spacing: 8) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 32))
                .foregroundColor(.orange)
            Text("هنوز کسی امتیاز نگرفته!")
                .font(.headline)
            Text("گردونه رو بچرخون و با انجام دادن چالش‌ها امتیاز بگیر.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .partyCard(cornerRadius: 20)
    }

    private func rankBadge(rank: Int) -> some View {
        Group {
            switch rank {
            case 0:
                Text("🥇").font(.title3)
            case 1:
                Text("🥈").font(.title3)
            case 2:
                Text("🥉").font(.title3)
            default:
                Text("\(rank + 1)")
                    .font(.subheadline.bold())
                    .foregroundColor(.secondary)
                    .frame(width: 26)
            }
        }
        .frame(width: 28)
    }

    private func scoreColor(_ score: Int) -> Color {
        if score > 0 { return .green }
        if score < 0 { return .red }
        return .secondary
    }
}
