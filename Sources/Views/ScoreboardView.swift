import SwiftUI

struct ScoreboardView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(store.sortedPlayers.enumerated()), id: \.element.id) { rank, player in
                            HStack(spacing: 14) {
                                rankBadge(rank: rank)

                                Circle()
                                    .fill(AppTheme.playerColor(at: player.colorIndex))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Text(String(player.name.prefix(1)))
                                            .font(.headline.bold())
                                            .foregroundColor(.white)
                                    )

                                Text(player.name)
                                    .font(.body.weight(.semibold))

                                Spacer()

                                Text("\(player.score) امتیاز")
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(scoreColor(player.score).opacity(0.15))
                                    .foregroundColor(scoreColor(player.score))
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }

                        Button {
                            showResetAlert = true
                        } label: {
                            Label("صفر کردن همه امتیازها", systemImage: "arrow.counterclockwise")
                                .font(.subheadline.bold())
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.red.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .padding(.top, 8)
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
