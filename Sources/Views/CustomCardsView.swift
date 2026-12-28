import SwiftUI

struct CustomCardsView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedCategory: CardCategory = .friendly
    @State private var selectedType: CardType = .truth
    @State private var cardText = ""
    @State private var filterCategory: CardCategory?
    @State private var showSavedBanner = false
    @FocusState private var isCardFieldFocused: Bool

    private var filteredCards: [GameCard] {
        guard let filterCategory else { return store.customCards }
        return store.customCards.filter { $0.category == filterCategory }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.partyBackground(for: colorScheme)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isCardFieldFocused = false
                        hideKeyboard()
                    }

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 16) {
                            addCardForm
                                .id("addCardForm")

                            if showSavedBanner {
                                Label("کارت با موفقیت اضافه شد!", systemImage: "checkmark.circle.fill")
                                    .font(.caption.bold())
                                    .foregroundColor(.green)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.green.opacity(0.16))
                                    .clipShape(Capsule())
                                    .transition(.scale.combined(with: .opacity))
                            }

                            filterBar

                            if filteredCards.isEmpty {
                                emptyStateCard
                            } else {
                                VStack(spacing: 10) {
                                    ForEach(filteredCards) { card in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: card.type.systemImage)
                                                .font(.subheadline.bold())
                                                .foregroundColor(.white)
                                                .frame(width: 36, height: 36)
                                                .background(AppTheme.gradient(for: card.type))
                                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(card.text)
                                                    .font(.body)
                                                HStack(spacing: 8) {
                                                    Text(card.type.title)
                                                        .font(.caption2.bold())
                                                        .padding(.horizontal, 9)
                                                        .padding(.vertical, 3)
                                                        .background(AppTheme.accentColor(for: card.type).opacity(0.15))
                                                        .foregroundColor(AppTheme.accentColor(for: card.type))
                                                        .clipShape(Capsule())

                                                    Text(card.category.title)
                                                        .font(.caption2.bold())
                                                        .padding(.horizontal, 9)
                                                        .padding(.vertical, 3)
                                                        .background(Color(.tertiarySystemFill))
                                                        .foregroundColor(.secondary)
                                                        .clipShape(Capsule())
                                                }
                                            }

                                            Spacer()

                                            Button {
                                                isCardFieldFocused = false
                                                hideKeyboard()
                                                store.deleteCustomCard(id: card.id)
                                            } label: {
                                                Image(systemName: "trash")
                                                    .font(.subheadline)
                                                    .foregroundColor(.red)
                                                    .frame(width: 34, height: 34)
                                                    .background(Color.red.opacity(0.12))
                                                    .clipShape(Circle())
                                            }
                                            .buttonStyle(PartyButtonStyle())
                                            .accessibilityLabel("حذف کارت")
                                        }
                                        .padding(14)
                                        .partyCard(cornerRadius: 16)
                                    }
                                }
                            }
                        }
                        .padding()
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if isCardFieldFocused {
                                isCardFieldFocused = false
                                hideKeyboard()
                            }
                        }
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: isCardFieldFocused) { focused in
                        if focused {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                withAnimation {
                                    proxy.scrollTo("saveCardButton", anchor: .bottom)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("کارت‌های من")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("تمام") {
                        isCardFieldFocused = false
                        hideKeyboard()
                    }
                    .font(.headline)
                    .foregroundColor(AppTheme.brandAccent)
                }
            }
        }
    }

    private var addCardForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("کارت جدید بساز", systemImage: "plus.square.on.square")
                .font(.headline)

            Picker("نوع کارت", selection: $selectedType) {
                ForEach(CardType.allCases) { type in
                    Text(type.title).tag(type)
                }
            }
            .pickerStyle(.segmented)

            Picker("دسته‌بندی", selection: $selectedCategory) {
                ForEach(CardCategory.allCases) { category in
                    Text(category.title).tag(category)
                }
            }
            .pickerStyle(.segmented)

            TextField("متن سوال یا جرئت رو بنویس...", text: $cardText, axis: .vertical)
                .focused($isCardFieldFocused)
                .lineLimit(2...4)
                .padding(12)
                .background(Color(.systemBackground).opacity(colorScheme == .dark ? 0.45 : 0.95))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            isCardFieldFocused ? AppTheme.accentColor(for: selectedType) : Color.clear,
                            lineWidth: 1.5
                        )
                )

            Button {
                handleAddCard()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                    Text("افزودن به بازی")
                        .font(.subheadline.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    cardText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? AnyShapeStyle(Color.gray.opacity(0.4))
                    : AnyShapeStyle(AppTheme.gradient(for: selectedType))
                )
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .id("saveCardButton")
            .buttonStyle(PartyButtonStyle())
            .disabled(cardText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
        .partyCard(cornerRadius: 20)
    }

    private var emptyStateCard: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.gradient(for: .friendly))
                    .frame(width: 68, height: 68)
                Image(systemName: "sparkles")
                    .font(.title)
                    .foregroundColor(.white)
            }
            Text("هنوز کارت سفارشی اضافه نکردی")
                .font(.headline)
            Text("سوال یا چالش خودت رو بالا بنویس تا تو بازی نمایش داده بشه.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .partyCard(cornerRadius: 20)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "همه (\(store.customCards.count))", isSelected: filterCategory == nil) {
                    filterCategory = nil
                }

                ForEach(CardCategory.allCases) { category in
                    let count = store.customCards.filter { $0.category == category }.count
                    filterChip(title: "\(category.title) (\(count))", isSelected: filterCategory == category) {
                        filterCategory = category
                    }
                }
            }
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            isCardFieldFocused = false
            hideKeyboard()
            HapticManager.selection()
            action()
        } label: {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    isSelected
                    ? AnyShapeStyle(AppTheme.brandAccent)
                    : AnyShapeStyle(AppTheme.cardSurface(for: colorScheme))
                )
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : AppTheme.cardBorder(for: colorScheme), lineWidth: 1)
                )
        }
        .buttonStyle(PartyButtonStyle())
    }

    private func handleAddCard() {
        if store.addCustomCard(category: selectedCategory, type: selectedType, text: cardText) {
            cardText = ""
            isCardFieldFocused = false
            hideKeyboard()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                showSavedBanner = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    showSavedBanner = false
                }
            }
        }
    }
}
