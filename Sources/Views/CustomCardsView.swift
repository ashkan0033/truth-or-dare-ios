import SwiftUI

struct CustomCardsView: View {
    @EnvironmentObject private var store: GameStore

    @State private var selectedCategory: CardCategory = .friendly
    @State private var selectedType: CardType = .truth
    @State private var cardText = ""
    @State private var filterCategory: CardCategory?
    @State private var showSavedBanner = false

    private var filteredCards: [GameCard] {
        guard let filterCategory else { return store.customCards }
        return store.customCards.filter { $0.category == filterCategory }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        addCardForm

                        if showSavedBanner {
                            Label("کارت با موفقیت اضافه شد!", systemImage: "checkmark.circle.fill")
                                .font(.caption.bold())
                                .foregroundColor(.green)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.green.opacity(0.14))
                                .clipShape(Capsule())
                        }

                        filterBar

                        if filteredCards.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "square.stack.3d.up")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                                Text("هنوز کارت سفارشی اضافه نکردی")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("سوال یا جرئت خودت رو بالا بنویس تا تو بازی نمایش داده بشه.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        } else {
                            VStack(spacing: 10) {
                                ForEach(filteredCards) { card in
                                    HStack(alignment: .top, spacing: 12) {
                                        Image(systemName: card.type.systemImage)
                                            .font(.subheadline.bold())
                                            .foregroundColor(.white)
                                            .frame(width: 34, height: 34)
                                            .background(AppTheme.accentColor(for: card.type))
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(card.text)
                                                .font(.body)
                                            HStack(spacing: 8) {
                                                Text(card.type.title)
                                                    .font(.caption2.bold())
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 3)
                                                    .background(AppTheme.accentColor(for: card.type).opacity(0.15))
                                                    .foregroundColor(AppTheme.accentColor(for: card.type))
                                                    .clipShape(Capsule())

                                                Text(card.category.title)
                                                    .font(.caption2.bold())
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 3)
                                                    .background(Color(.tertiarySystemFill))
                                                    .foregroundColor(.secondary)
                                                    .clipShape(Capsule())
                                            }
                                        }

                                        Spacer()

                                        Button {
                                            store.deleteCustomCard(id: card.id)
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.subheadline)
                                                .foregroundColor(.red)
                                                .frame(width: 34, height: 34)
                                                .background(Color.red.opacity(0.12))
                                                .clipShape(Circle())
                                        }
                                        .accessibilityLabel("حذف کارت")
                                    }
                                    .padding(14)
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("کارت‌های من")
        }
    }

    private var addCardForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("کارت جدید بساز")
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
                .lineLimit(2...4)
                .padding(12)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            Button {
                if store.addCustomCard(category: selectedCategory, type: selectedType, text: cardText) {
                    cardText = ""
                    withAnimation {
                        showSavedBanner = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation {
                            showSavedBanner = false
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                    Text("افزودن به بازی")
                        .font(.subheadline.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(
                    cardText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? AnyShapeStyle(Color.gray.opacity(0.4))
                    : AnyShapeStyle(AppTheme.gradient(for: selectedType))
                )
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .disabled(cardText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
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
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isSelected ? Color.primary : Color(.tertiarySystemFill))
                .foregroundColor(isSelected ? Color(.systemBackground) : .primary)
                .clipShape(Capsule())
        }
    }
}
