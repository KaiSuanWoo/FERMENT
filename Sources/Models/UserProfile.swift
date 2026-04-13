import Foundation

struct UserProfile {
    var totalPoints: Int = 0
    var goalsCompleted: Int = 0

    // MARK: - Shop Purchases

    var purchasedThemeIds: Set<String> = ["default"]
    var activeThemeId: String = "default"

    var purchasedCompanionIds: Set<String> = ["blobby"]
    var activeCompanionId: String = "blobby"

    var purchasedFlairIds: Set<String> = ["default"]
    var activeFlairId: String = "default"

    // Boosts are consumable — store owned count per boost ID
    var ownedBoosts: [String: Int] = [:]
    var activeBoosts: [ActiveBoost] = []
}
