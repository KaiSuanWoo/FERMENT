import SwiftUI

// MARK: - Shop Category

enum ShopCategory: String, CaseIterable, Identifiable {
    case palettes = "Palettes"
    case buddies  = "Buddies"
    case flair    = "Flair"
    case boosts   = "Boosts"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .palettes: return "paintpalette.fill"
        case .buddies:  return "pawprint.fill"
        case .flair:    return "party.popper.fill"
        case .boosts:   return "bolt.fill"
        }
    }
}

// MARK: - Purchasable Theme

struct PurchasableTheme: Identifiable, Equatable {
    let id: String
    let name: String
    let accent: Color
    let background: Color
    let connector: Color
    let cost: Int
    let icon: String
}

// MARK: - Companion

struct Companion: Identifiable, Equatable {
    let id: String
    let name: String
    let icon: String
    let color: Color
    let cost: Int
    let greetings: [String]
    let completionMessages: [String]
    let nudgeMessages: [String]
    let overdueMessages: [String]

    static func == (lhs: Companion, rhs: Companion) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Celebration Flair

struct CelebrationFlair: Identifiable, Equatable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let particleColors: [Color]
    let cost: Int

    static func == (lhs: CelebrationFlair, rhs: CelebrationFlair) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Boost

struct Boost: Identifiable, Equatable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let color: Color
    let cost: Int
    let durationHours: Int?  // nil = single-use consumable
}

// MARK: - Active Boost

struct ActiveBoost: Identifiable, Equatable {
    let id: UUID
    let boostId: String
    let activatedAt: Date
    let expiresAt: Date?

    init(id: UUID = UUID(), boostId: String, activatedAt: Date = Date(), expiresAt: Date? = nil) {
        self.id = id
        self.boostId = boostId
        self.activatedAt = activatedAt
        self.expiresAt = expiresAt
    }

    var isExpired: Bool {
        guard let expiresAt else { return false }
        return Date() > expiresAt
    }
}
