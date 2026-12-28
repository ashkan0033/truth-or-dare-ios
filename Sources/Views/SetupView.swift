import SwiftUI

struct SetupView: View {
    @EnvironmentObject private var store: GameStore
    var onStartGame: () -> Void

    @State private var newPlayerName = ""
    @State private var editingPlayer: Player?
    @State private var editedName = ""
    @State private var showLimitAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        addPlayerCard

                        playersListSection

                        Button {
                            HapticManager.impact(.medium)
                            onStartGame()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                Text("شروع بازی")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(AppTheme.gradient(for: .funny))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: Color.pink.opacity(0.28), radius: 8, y: 4)
                        }
                        .padding(.top, 4)
                    }
                    .padding()
                }
            }
            .navigationTitle("بازیکنان")
            .alert("ویرایش نام بازیکن", isPresented: Binding(
                get: { editingPlayer != nil },
                set: { if !$0 { editingPlayer = nil } }
            )) {
                TextField("نام بازیکن", text: $editedName)
                Button("ذخیره") {
                    if let player = editingPlayer {
                        store.updatePlayerName(id: player.id, newName: editedName)
                    }
                    editingPlayer = nil
                }
                Button("لغو", role: .cancel) {
                    editingPlayer = nil
                }
            }
            .alert("حداکثر ظرفیت", isPresented: $showLimitAlert) {
                Button("باشه", role: .cancel) {}
            } message: {
                Text("حداکثر \(GameStore.maxPlayers) بازیکن می‌تونید اضافه کنید.")
            }
        }
    }

    private var addPlayerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("افزودن بازیکن جدید")
                    .font(.headline)
                Spacer()
                Text("\(store.players.count) از \(GameStore.maxPlayers)")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(.tertiarySystemFill))
                    .clipShape(Capsule())
            }

            HStack(spacing: 10) {
                TextField("اسم بازیکن رو بنویس...", text: $newPlayerName)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .submitLabel(.done)
                    .onSubmit {
                        handleAddPlayer()
                    }

                Button(action: handleAddPlayer) {
                    Image(systemName: "plus")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(width: 46, height: 46)
                        .background(
                            newPlayerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? Color.gray.opacity(0.45)
                            : Color(red: 0.22, green: 0.56, blue: 0.98)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .disabled(newPlayerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Text("برای شروع حداقل \(GameStore.minPlayers) و حداکثر \(GameStore.maxPlayers) بازیکن لازمه.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground).opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var playersListSection: some View {
        VStack(spacing: 10) {
            ForEach(store.players) { player in
                HStack(spacing: 12) {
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
                        Text("امتیاز: \(player.score)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Button {
                        editedName = player.name
                        editingPlayer = player
                    } label: {
                        Image(systemName: "pencil")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.blue)
                            .frame(width: 36, height: 36)
                            .background(Color.blue.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("ویرایش \(player.name)")

                    Button {
                        store.removePlayer(id: player.id)
                    } label: {
                        Image(systemName: "trash")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(store.players.count > GameStore.minPlayers ? .red : .gray.opacity(0.4))
                            .frame(width: 36, height: 36)
                            .background(
                                (store.players.count > GameStore.minPlayers ? Color.red : Color.gray)
                                    .opacity(0.12)
                            )
                            .clipShape(Circle())
                    }
                    .disabled(store.players.count <= GameStore.minPlayers)
                    .accessibilityLabel("حذف \(player.name)")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private func handleAddPlayer() {
        if store.players.count >= GameStore.maxPlayers {
            showLimitAlert = true
            return
        }
        if store.addPlayer(name: newPlayerName) {
            newPlayerName = ""
        }
    }
}
