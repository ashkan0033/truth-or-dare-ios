import Foundation
import SwiftUI

final class GameStore: ObservableObject {
    static let minPlayers = 2
    static let maxPlayers = 12

    private enum StorageKeys {
        static let players = "tod_players_v1"
        static let customCards = "tod_custom_cards_v1"
        static let selectedCategory = "tod_selected_category_v1"
        static let usedCardIDs = "tod_used_card_ids_v1"
    }

    @Published var players: [Player] = [] {
        didSet { savePlayers() }
    }

    @Published var customCards: [GameCard] = [] {
        didSet { saveCustomCards() }
    }

    @Published var selectedCategory: CardCategory = .friendly {
        didSet {
            UserDefaults.standard.set(selectedCategory.rawValue, forKey: StorageKeys.selectedCategory)
        }
    }

    @Published var selectedPlayerID: UUID?
    @Published var activeCard: GameCard?
    @Published var deckResetNotice: String?

    private var builtInCards: [GameCard] = []
    private var usedCardIDsByDeck: [String: Set<String>] = [:]

    init() {
        loadBuiltInCards()
        loadPersistedState()
    }

    var selectedPlayer: Player? {
        guard let id = selectedPlayerID else { return nil }
        return players.first(where: { $0.id == id })
    }

    var canSpin: Bool {
        players.count >= Self.minPlayers
    }

    var sortedPlayers: [Player] {
        players.sorted {
            if $0.score != $1.score {
                return $0.score > $1.score
            }
            return $0.name < $1.name
        }
    }

    // MARK: - Player Management

    @discardableResult
    func addPlayer(name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, players.count < Self.maxPlayers else { return false }

        let nextColorIndex = nextAvailableColorIndex()
        players.append(Player(name: trimmed, score: 0, colorIndex: nextColorIndex))
        HapticManager.impact(.light)
        return true
    }

    func updatePlayerName(id: UUID, newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = players.firstIndex(where: { $0.id == id }) else { return }
        players[index].name = trimmed
    }

    func removePlayer(id: UUID) {
        guard players.count > Self.minPlayers else { return }
        players.removeAll { $0.id == id }
        if selectedPlayerID == id {
            selectedPlayerID = nil
        }
        HapticManager.impact(.light)
    }

    func adjustScore(for playerID: UUID, delta: Int) {
        guard let index = players.firstIndex(where: { $0.id == playerID }) else { return }
        players[index].score += delta
    }

    func completeActiveCard() {
        guard let playerID = selectedPlayerID else {
            activeCard = nil
            return
        }
        adjustScore(for: playerID, delta: 1)
        HapticManager.notification(.success)
        activeCard = nil
    }

    func skipActiveCard() {
        guard let playerID = selectedPlayerID else {
            activeCard = nil
            return
        }
        adjustScore(for: playerID, delta: -1)
        HapticManager.notification(.warning)
        activeCard = nil
    }

    func resetScores() {
        for index in players.indices {
            players[index].score = 0
        }
        selectedPlayerID = nil
        activeCard = nil
        HapticManager.notification(.success)
    }

    // MARK: - Cards & Decks

    func allCards(for category: CardCategory, type: CardType) -> [GameCard] {
        let builtIn = builtInCards.filter { $0.category == category && $0.type == type }
        let custom = customCards.filter { $0.category == category && $0.type == type }
        return builtIn + custom
    }

    func remainingCount(for category: CardCategory, type: CardType) -> Int {
        let cards = allCards(for: category, type: type)
        let key = deckKey(category: category, type: type)
        let used = usedCardIDsByDeck[key] ?? []
        let remaining = cards.filter { !used.contains($0.id) }.count
        return remaining
    }

    func drawCard(type: CardType) {
        let deck = allCards(for: selectedCategory, type: type)
        guard !deck.isEmpty else { return }

        let key = deckKey(category: selectedCategory, type: type)
        var used = usedCardIDsByDeck[key] ?? []
        var available = deck.filter { !used.contains($0.id) }

        if available.isEmpty {
            used.removeAll()
            available = deck
            deckResetNotice = "کارت‌های \(type.title) دسته «\(selectedCategory.title)» دوباره بر خوردن!"
        } else {
            deckResetNotice = nil
        }

        guard let picked = available.randomElement() else { return }
        used.insert(picked.id)
        usedCardIDsByDeck[key] = used
        saveUsedCardIDs()

        HapticManager.impact(.heavy)
        activeCard = picked
    }

    func addCustomCard(category: CardCategory, type: CardType, text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        let card = GameCard(
            id: "custom_\(UUID().uuidString)",
            category: category,
            type: type,
            text: trimmed,
            isCustom: true
        )
        customCards.insert(card, at: 0)
        HapticManager.notification(.success)
        return true
    }

    func deleteCustomCard(id: String) {
        customCards.removeAll { $0.id == id }
        for key in usedCardIDsByDeck.keys {
            usedCardIDsByDeck[key]?.remove(id)
        }
        saveUsedCardIDs()
        HapticManager.impact(.light)
    }

    // MARK: - Persistence

    private func deckKey(category: CardCategory, type: CardType) -> String {
        "\(category.rawValue)_\(type.rawValue)"
    }

    private func nextAvailableColorIndex() -> Int {
        let used = Set(players.map { $0.colorIndex })
        for index in 0..<AppTheme.playerColors.count {
            if !used.contains(index) { return index }
        }
        return players.count % AppTheme.playerColors.count
    }

    private func loadBuiltInCards() {
        guard let url = Bundle.main.url(forResource: "cards", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(CardsJSONFile.self, from: data) else {
            return
        }

        var cards: [GameCard] = []
        for entry in decoded.categories {
            guard let category = CardCategory(rawValue: entry.id) else { continue }
            for (index, text) in entry.truths.enumerated() {
                cards.append(GameCard(
                    id: "\(category.rawValue)_truth_\(index)",
                    category: category,
                    type: .truth,
                    text: text,
                    isCustom: false
                ))
            }
            for (index, text) in entry.dares.enumerated() {
                cards.append(GameCard(
                    id: "\(category.rawValue)_dare_\(index)",
                    category: category,
                    type: .dare,
                    text: text,
                    isCustom: false
                ))
            }
        }
        builtInCards = cards
    }

    private func loadPersistedState() {
        let defaults = UserDefaults.standard

        if let data = defaults.data(forKey: StorageKeys.players),
           let decoded = try? JSONDecoder().decode([Player].self, from: data),
           !decoded.isEmpty {
            players = decoded
        } else {
            players = [
                Player(name: "بازیکن ۱", score: 0, colorIndex: 0),
                Player(name: "بازیکن ۲", score: 0, colorIndex: 1),
                Player(name: "بازیکن ۳", score: 0, colorIndex: 2)
            ]
        }

        if let data = defaults.data(forKey: StorageKeys.customCards),
           let decoded = try? JSONDecoder().decode([GameCard].self, from: data) {
            customCards = decoded
        }

        if let rawCategory = defaults.string(forKey: StorageKeys.selectedCategory),
           let category = CardCategory(rawValue: rawCategory) {
            selectedCategory = category
        }

        if let data = defaults.data(forKey: StorageKeys.usedCardIDs),
           let decoded = try? JSONDecoder().decode([String: [String]].self, from: data) {
            usedCardIDsByDeck = decoded.mapValues { Set($0) }
        }
    }

    private func savePlayers() {
        if let data = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(data, forKey: StorageKeys.players)
        }
    }

    private func saveCustomCards() {
        if let data = try? JSONEncoder().encode(customCards) {
            UserDefaults.standard.set(data, forKey: StorageKeys.customCards)
        }
    }

    private func saveUsedCardIDs() {
        let serializable = usedCardIDsByDeck.mapValues { Array($0) }
        if let data = try? JSONEncoder().encode(serializable) {
            UserDefaults.standard.set(data, forKey: StorageKeys.usedCardIDs)
        }
    }
}
