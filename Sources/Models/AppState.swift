import Foundation
import SwiftUI

@Observable
class AppState {
    var goals: [Goal] = Goal.previews
    var profile: UserProfile = UserProfile(
        totalPoints: 9999,
        goalsCompleted: 5,
        purchasedThemeIds: Set(ShopCatalog.themes.map(\.id)),
        activeThemeId: "default",
        purchasedCompanionIds: Set(ShopCatalog.companions.map(\.id)),
        activeCompanionId: "blobby",
        purchasedFlairIds: Set(ShopCatalog.flair.map(\.id)),
        activeFlairId: "default",
        ownedBoosts: Dictionary(uniqueKeysWithValues: ShopCatalog.boosts.map { ($0.id, 3) }),
        activeBoosts: []
    )
    var pendingGoalId: UUID? = nil  // Set by RoadmapsView to jump to a goal on the Map tab

    // MARK: - Computed

    var activeGoals: [Goal] {
        goals.filter { $0.phase == .drafting || $0.phase == .committed }
    }

    var archivedGoals: [Goal] {
        goals.filter { $0.phase == .archived }
    }

    var completedGoals: [Goal] {
        goals.filter { $0.phase == .completed }
    }

    // MARK: - Goal Actions

    func commitGoal(id: UUID, deadline: Date) {
        guard let gi = goals.firstIndex(where: { $0.id == id }) else { return }
        goals[gi].phase = .committed
        goals[gi].deadline = deadline
        goals[gi].committedAt = Date()
    }

    func completeStep(goalId: UUID, stepId: UUID) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }),
              let si = goals[gi].steps.firstIndex(where: { $0.id == stepId }) else { return }

        goals[gi].steps[si].state = .completed

        // Award points (check for Double Brew boost)
        let isOnTime = !goals[gi].isOverdue
        var pts = PointsConfig.stepCompleted
        if isOnTime { pts += PointsConfig.stepCompletedOnTime }
        if hasActiveBoost("double_brew") { pts *= 2 }
        goals[gi].pointsEarned += pts
        profile.totalPoints += pts

        // Advance next pending step
        if let next = goals[gi].steps.firstIndex(where: { $0.state == .pending }) {
            goals[gi].steps[next].state = .active
        }

        // Check goal completion
        if goals[gi].isCompleted {
            goals[gi].phase = .completed
            goals[gi].completedAt = Date()
            var bonus = PointsConfig.goalCompleted
            if isOnTime { bonus += PointsConfig.goalCompletedOnTime }
            goals[gi].pointsEarned += bonus
            profile.totalPoints += bonus
            profile.goalsCompleted += 1
        }
    }

    func deleteStep(goalId: UUID, stepId: UUID, reason: String) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }),
              let si = goals[gi].steps.firstIndex(where: { $0.id == stepId }) else { return }

        let stepText = goals[gi].steps[si].text
        let penalty = PointsConfig.stepDeletionPenalty

        let record = DeletionRecord(stepText: stepText, reason: reason, pointsDeducted: penalty)
        goals[gi].deletionLog.append(record)
        goals[gi].pointsEarned -= penalty
        profile.totalPoints -= penalty

        goals[gi].steps.remove(at: si)

        // If we removed the active step, activate the next pending one
        if !goals[gi].steps.contains(where: { $0.state == .active }),
           let next = goals[gi].steps.firstIndex(where: { $0.state == .pending }) {
            goals[gi].steps[next].state = .active
        }
    }

    func removeStepFree(goalId: UUID, stepId: UUID) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }),
              let si = goals[gi].steps.firstIndex(where: { $0.id == stepId }) else { return }
        goals[gi].steps.remove(at: si)

        if !goals[gi].steps.contains(where: { $0.state == .active }),
           let next = goals[gi].steps.firstIndex(where: { $0.state == .pending }) {
            goals[gi].steps[next].state = .active
        }
    }

    func archiveGoal(id: UUID) {
        guard let gi = goals.firstIndex(where: { $0.id == id }) else { return }
        goals[gi].phase = .archived
    }

    func applyOverduePenalty(goalId: UUID) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }),
              !goals[gi].overduePenaltyApplied else { return }

        // Check for Streak Shield boost
        if let shieldIndex = profile.activeBoosts.firstIndex(where: { $0.boostId == "streak_shield" }) {
            profile.activeBoosts.remove(at: shieldIndex)
            return  // Penalty blocked
        }

        goals[gi].overduePenaltyApplied = true
        goals[gi].pointsEarned -= PointsConfig.overduePenalty
        profile.totalPoints -= PointsConfig.overduePenalty
    }

    // MARK: - Step Editing

    func editStep(goalId: UUID, stepId: UUID, newTitle: String, newNotes: String) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }),
              let si = goals[gi].steps.firstIndex(where: { $0.id == stepId }) else { return }
        goals[gi].steps[si].text = newTitle
        goals[gi].steps[si].notes = newNotes
    }

    func editStepIcon(goalId: UUID, stepId: UUID, icon: String?) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }),
              let si = goals[gi].steps.firstIndex(where: { $0.id == stepId }) else { return }
        goals[gi].steps[si].icon = icon
    }

    func insertStep(goalId: UUID, afterIndex: Int) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }) else { return }
        let newStep = MicroStep(text: "New step", state: .pending)
        goals[gi].steps.insert(newStep, at: afterIndex + 1)
    }

    func moveStep(goalId: UUID, from: Int, to: Int) {
        guard let gi = goals.firstIndex(where: { $0.id == goalId }) else { return }
        let toOffset = to > from ? to + 1 : to
        goals[gi].steps.move(fromOffsets: IndexSet(integer: from), toOffset: toOffset)
    }

    func addGoal(_ goal: Goal) {
        var newGoal = goal
        // Head Start boost: +25 bonus points for new goals
        if let headStartIndex = profile.activeBoosts.firstIndex(where: { $0.boostId == "head_start" }) {
            newGoal.pointsEarned += 25
            profile.totalPoints += 25
            profile.activeBoosts.remove(at: headStartIndex)
        }
        goals.append(newGoal)
    }

    func renameGoal(id: UUID, title: String) {
        guard let gi = goals.firstIndex(where: { $0.id == id }) else { return }
        goals[gi].title = title
    }

    // MARK: - Shop Actions

    func purchaseTheme(_ theme: PurchasableTheme) -> Bool {
        guard profile.totalPoints >= theme.cost else { return false }
        profile.totalPoints -= theme.cost
        profile.purchasedThemeIds.insert(theme.id)
        return true
    }

    func equipTheme(id: String) {
        guard profile.purchasedThemeIds.contains(id) else { return }
        profile.activeThemeId = id
    }

    func purchaseCompanion(_ companion: Companion) -> Bool {
        guard profile.totalPoints >= companion.cost else { return false }
        profile.totalPoints -= companion.cost
        profile.purchasedCompanionIds.insert(companion.id)
        return true
    }

    func equipCompanion(id: String) {
        guard profile.purchasedCompanionIds.contains(id) else { return }
        profile.activeCompanionId = id
    }

    func purchaseFlair(_ flair: CelebrationFlair) -> Bool {
        guard profile.totalPoints >= flair.cost else { return false }
        profile.totalPoints -= flair.cost
        profile.purchasedFlairIds.insert(flair.id)
        return true
    }

    func equipFlair(id: String) {
        guard profile.purchasedFlairIds.contains(id) else { return }
        profile.activeFlairId = id
    }

    func purchaseBoost(_ boost: Boost) -> Bool {
        guard profile.totalPoints >= boost.cost else { return false }
        profile.totalPoints -= boost.cost
        profile.ownedBoosts[boost.id, default: 0] += 1
        return true
    }

    func activateBoost(_ boost: Boost) {
        guard let count = profile.ownedBoosts[boost.id], count > 0 else { return }
        profile.ownedBoosts[boost.id] = count - 1

        let expiry: Date? = boost.durationHours.map {
            Calendar.current.date(byAdding: .hour, value: $0, to: Date())!
        }
        let active = ActiveBoost(boostId: boost.id, expiresAt: expiry)
        profile.activeBoosts.append(active)
    }

    func hasActiveBoost(_ boostId: String) -> Bool {
        // Clean expired boosts and check
        profile.activeBoosts.removeAll { $0.isExpired }
        return profile.activeBoosts.contains { $0.boostId == boostId }
    }

    // MARK: - Shop Computed

    var activeThemeOverride: ThemeOverride {
        guard let theme = ShopCatalog.theme(id: profile.activeThemeId), theme.id != "default" else {
            return ThemeOverride()
        }
        return ThemeOverride(accent: theme.accent, background: theme.background, connector: theme.connector)
    }

    var activeCompanion: Companion? {
        ShopCatalog.companion(id: profile.activeCompanionId)
    }

    var activeFlairColors: [Color]? {
        guard let flair = ShopCatalog.flairItem(id: profile.activeFlairId), flair.id != "default" else {
            return nil
        }
        return flair.particleColors
    }
}
