import Foundation

enum CardCategory: String, CaseIterable, Identifiable, Codable {
    case friendly
    case family
    case funny

    var id: String { rawValue }

    var title: String {
        switch self {
        case .friendly: return "دوستانه"
        case .family: return "خانوادگی"
        case .funny: return "خنده‌دار"
        }
    }

    var systemImage: String {
        switch self {
        case .friendly: return "sparkles"
        case .family: return "house.fill"
        case .funny: return "face.smiling.inverse"
        }
    }
}

enum CardType: String, CaseIterable, Identifiable, Codable {
    case truth
    case dare

    var id: String { rawValue }

    var title: String {
        switch self {
        case .truth: return "حقیقت"
        case .dare: return "جرئت"
        }
    }

    var systemImage: String {
        switch self {
        case .truth: return "bubble.left.and.text.bubble.right.fill"
        case .dare: return "flame.fill"
        }
    }
}

struct Player: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var score: Int
    var colorIndex: Int

    init(id: UUID = UUID(), name: String, score: Int = 0, colorIndex: Int = 0) {
        self.id = id
        self.name = name
        self.score = score
        self.colorIndex = colorIndex
    }
}

struct GameCard: Identifiable, Codable, Equatable {
    let id: String
    let category: CardCategory
    let type: CardType
    let text: String
    let isCustom: Bool

    init(id: String = UUID().uuidString, category: CardCategory, type: CardType, text: String, isCustom: Bool = false) {
        self.id = id
        self.category = category
        self.type = type
        self.text = text
        self.isCustom = isCustom
    }
}

struct CardsJSONFile: Codable {
    struct CategoryEntry: Codable {
        let id: String
        let title: String
        let truths: [String]
        let dares: [String]
    }

    let categories: [CategoryEntry]
}
