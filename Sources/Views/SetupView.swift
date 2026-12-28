import SwiftUI

struct SetupView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.colorScheme) private var colorScheme
    var onStartGame: () -> Void

    @State private var newPlayerName = ""
    @State private var editingPlayer: Player?
    @State private var editedName = ""
    @State private var showLimitAlert = false
    @FocusState private var isNameFieldFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.partyBackground(for: colorScheme)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isNameFieldFocused = false
                        hideKeyboard()
                    }

                ScrollView {
                    VStack(spacing: 16) {
                        addPlayerCard

                        playersListSection

                        Button {
                            isNameFieldFocused = false
                            hideKeyboard()
                            HapticManager.impact(.medium)
                            onStartGame()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                Text("شروع بازی")
                                    .font(.headline.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppTheme.gradient(for: .funny))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .shadow(color: AppTheme.brandAccent.opacity(0.35), radius: 10, y: 5)
                        }
                        .buttonStyle(PartyButtonStyle())
                        .padding(.top, 4)
                    }
                    .padding()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if isNameFieldFocused {
                            isNameFieldFocused = false
                            hideKeyboard()
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("بازیکنان")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("تمام") {
                        isNameFieldFocused = false
                        hideKeyboard()
                    }
                    .font(.headline)
                    .foregroundColor(AppTheme.brandAccent)
                }
            }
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
                    hideKeyboard()
                }
                Button("لغو", role: .cancel) {
                    editingPlayer = nil
                    hideKeyboard()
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
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("افزودن بازیکن جدید", systemImage: "person.badge.plus")
                    .font(.headline)
                Spacer()
                Text("\(store.players.count) از \(GameStore.maxPlayers)")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(AppTheme.brandAccent.opacity(0.15))
                    .foregroundColor(AppTheme.brandAccent)
                    .clipShape(Capsule())
            }

            HStack(spacing: 10) {
                TextField("اسم بازیکن رو بنویس...", text: $newPlayerName)
                    .focused($isNameFieldFocused)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(.systemBackground).opacity(colorScheme == .dark ? 0.45 : 0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isNameFieldFocused ? AppTheme.brandAccent : Color.clear, lineWidth: 1.5)
                    )
                    .submitLabel(.done)
                    .onSubmit {
                        if !newPlayerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            handleAddPlayer()
                        } else {
                            isNameFieldFocused = false
                            hideKeyboard()
                        }
                    }

                Button(action: handleAddPlayer) {
                    Image(systemName: "plus")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(width: 48, height: 48)
                        .background(
                            newPlayerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? AnyShapeStyle(Color.gray.opacity(0.45))
                            : AnyShapeStyle(AppTheme.gradient(for: .truth))
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(PartyButtonStyle())
                .disabled(newPlayerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Text("برای شروع حداقل \(GameStore.minPlayers) و حداکثر \(GameStore.maxPlayers) بازیکن لازمه.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .partyCard(cornerRadius: 20)
    }

    private var playersListSection: some View {
        VStack(spacing: 10) {
            ForEach(store.players) { player in
                HStack(spacing: 12) {
                    Circle()
                        .fill(AppTheme.playerColor(at: player.colorIndex))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Text(String(player.name.prefix(1)))
                                .font(.headline.bold())
                                .foregroundColor(.white)
                        )
                        .shadow(color: AppTheme.playerColor(at: player.colorIndex).opacity(0.32), radius: 5, y: 2)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(player.name)
                            .font(.body.weight(.semibold))
                        Text("امتیاز: \(player.score)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Button {
                        isNameFieldFocused = false
                        hideKeyboard()
                        editedName = player.name
                        editingPlayer = player
                    } label: {
                        Image(systemName: "pencil")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.truthPrimary)
                            .frame(width: 36, height: 36)
                            .background(AppTheme.truthPrimary.opacity(0.14))
                            .clipShape(Circle())
                    }
                    .buttonStyle(PartyButtonStyle())
                    .accessibilityLabel("ویرایش \(player.name)")

                    Button {
                        isNameFieldFocused = false
                        hideKeyboard()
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
                    .buttonStyle(PartyButtonStyle())
                    .disabled(store.players.count <= GameStore.minPlayers)
                    .accessibilityLabel("حذف \(player.name)")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .partyCard(cornerRadius: 16)
            }
        }
    }

    private func handleAddPlayer() {
        if store.players.count >= GameStore.maxPlayers {
            showLimitAlert = true
            isNameFieldFocused = false
            hideKeyboard()
            return
        }
        if store.addPlayer(name: newPlayerName) {
            newPlayerName = ""
            isNameFieldFocused = false
            hideKeyboard()
        }
    }
}
