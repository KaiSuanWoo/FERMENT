import SwiftUI

/// Point Shop — tabbed shop with Palettes, Buddies, Flair, and Boosts.
struct PointShopView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: ShopCategory = .palettes
    @State private var appeared = false
    @State private var pendingPurchase: PendingPurchase? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 36, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 16)

            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Point Shop")
                        .font(FermentTheme.Typography.headingFallback(24))
                        .foregroundColor(FermentTheme.Colors.secondary)
                    Text("Spend your hard-earned points")
                        .font(FermentTheme.Typography.bodyFallback(13))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                }
                Spacer()
                pointsBadge
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)

            // Tab bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ShopCategory.allCases) { tab in
                        let selected = selectedTab == tab
                        Button {
                            withAnimation(FermentTheme.Animation.snapSpring) { selectedTab = tab }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 12, weight: .semibold))
                                Text(tab.rawValue)
                                    .font(FermentTheme.Typography.bodyFallback(13))
                            }
                            .foregroundColor(selected ? .white : FermentTheme.Colors.secondary.opacity(0.6))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(selected ? FermentTheme.Colors.secondary : .white)
                                    .shadow(color: FermentTheme.Shadow.outerColor, radius: selected ? 6 : 3, x: 2, y: 2)
                                    .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: selected ? 6 : 3, x: -2, y: -2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 16)

            // Content
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 12) {
                    switch selectedTab {
                    case .palettes: palettesContent
                    case .buddies:  buddiesContent
                    case .flair:    flairContent
                    case .boosts:   boostsContent
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                appeared = true
            }
        }
        .sheet(item: $pendingPurchase) { purchase in
            PurchaseConfirmationView(
                name: purchase.name,
                icon: purchase.icon,
                color: purchase.color,
                cost: purchase.cost,
                currentPoints: appState.profile.totalPoints,
                onConfirm: {
                    purchase.action()
                    pendingPurchase = nil
                },
                onCancel: { pendingPurchase = nil }
            )
            .presentationDetents([.fraction(0.4)])
            .presentationCornerRadius(FermentTheme.Shape.cardRadius)
            .presentationBackground(.ultraThinMaterial)
        }
    }

    // MARK: - Points Badge

    private var pointsBadge: some View {
        HStack(spacing: 5) {
            Image(systemName: "star.fill")
                .font(.system(size: 14))
                .foregroundColor(FermentTheme.Colors.primary)
            Text("\(appState.profile.totalPoints)")
                .font(FermentTheme.Typography.headingFallback(18))
                .foregroundColor(FermentTheme.Colors.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(Color.white)
                .shadow(color: FermentTheme.Shadow.outerColor, radius: 6, x: 2, y: 2)
                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 6, x: -2, y: -2)
        )
    }

    // MARK: - Palettes Tab

    @ViewBuilder
    private var palettesContent: some View {
        ForEach(Array(ShopCatalog.themes.enumerated()), id: \.element.id) { i, theme in
            let state = itemState(
                purchased: appState.profile.purchasedThemeIds.contains(theme.id),
                equipped: appState.profile.activeThemeId == theme.id,
                cost: theme.cost
            )
            ShopItemCard(
                icon: theme.icon,
                name: theme.name,
                description: "Accent · Background · Connectors",
                cost: theme.cost,
                color: theme.accent,
                state: state,
                previewContent: AnyView(themePreview(theme)),
                onTap: { handleThemeTap(theme, state: state) }
            )
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .animation(FermentTheme.Animation.inflateSpring.delay(Double(i) * 0.05), value: appeared)
        }
    }

    private func themePreview(_ theme: PurchasableTheme) -> some View {
        HStack(spacing: 6) {
            Circle().fill(theme.accent).frame(width: 14, height: 14)
            Circle().fill(theme.background).frame(width: 14, height: 14)
                .overlay(Circle().stroke(Color.gray.opacity(0.2), lineWidth: 0.5))
            Circle().fill(theme.connector).frame(width: 14, height: 14)
        }
        .padding(.top, 2)
    }

    private func handleThemeTap(_ theme: PurchasableTheme, state: ShopItemState) {
        switch state {
        case .purchasable:
            pendingPurchase = PendingPurchase(
                name: theme.name, icon: theme.icon, color: theme.accent, cost: theme.cost
            ) {
                _ = appState.purchaseTheme(theme)
                appState.equipTheme(id: theme.id)
            }
        case .owned:
            withAnimation(FermentTheme.Animation.snapSpring) {
                appState.equipTheme(id: theme.id)
            }
        default: break
        }
    }

    // MARK: - Buddies Tab

    @ViewBuilder
    private var buddiesContent: some View {
        ForEach(Array(ShopCatalog.companions.enumerated()), id: \.element.id) { i, companion in
            let state = itemState(
                purchased: appState.profile.purchasedCompanionIds.contains(companion.id),
                equipped: appState.profile.activeCompanionId == companion.id,
                cost: companion.cost
            )
            ShopItemCard(
                icon: companion.icon,
                name: companion.name,
                description: companion.greetings.first ?? "",
                cost: companion.cost,
                color: companion.color,
                state: state,
                onTap: { handleCompanionTap(companion, state: state) }
            )
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .animation(FermentTheme.Animation.inflateSpring.delay(Double(i) * 0.05), value: appeared)
        }
    }

    private func handleCompanionTap(_ companion: Companion, state: ShopItemState) {
        switch state {
        case .purchasable:
            pendingPurchase = PendingPurchase(
                name: companion.name, icon: companion.icon, color: companion.color, cost: companion.cost
            ) {
                _ = appState.purchaseCompanion(companion)
                appState.equipCompanion(id: companion.id)
            }
        case .owned:
            withAnimation(FermentTheme.Animation.snapSpring) {
                appState.equipCompanion(id: companion.id)
            }
        default: break
        }
    }

    // MARK: - Flair Tab

    @ViewBuilder
    private var flairContent: some View {
        ForEach(Array(ShopCatalog.flair.enumerated()), id: \.element.id) { i, flair in
            let state = itemState(
                purchased: appState.profile.purchasedFlairIds.contains(flair.id),
                equipped: appState.profile.activeFlairId == flair.id,
                cost: flair.cost
            )
            ShopItemCard(
                icon: flair.icon,
                name: flair.name,
                description: flair.description,
                cost: flair.cost,
                color: flair.particleColors.first ?? .gray,
                state: state,
                previewContent: AnyView(flairPreview(flair)),
                onTap: { handleFlairTap(flair, state: state) }
            )
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .animation(FermentTheme.Animation.inflateSpring.delay(Double(i) * 0.05), value: appeared)
        }
    }

    private func flairPreview(_ flair: CelebrationFlair) -> some View {
        HStack(spacing: 4) {
            ForEach(0..<min(5, flair.particleColors.count), id: \.self) { i in
                Circle().fill(flair.particleColors[i]).frame(width: 10, height: 10)
            }
        }
        .padding(.top, 2)
    }

    private func handleFlairTap(_ flair: CelebrationFlair, state: ShopItemState) {
        switch state {
        case .purchasable:
            pendingPurchase = PendingPurchase(
                name: flair.name, icon: flair.icon, color: flair.particleColors.first ?? .gray, cost: flair.cost
            ) {
                _ = appState.purchaseFlair(flair)
                appState.equipFlair(id: flair.id)
            }
        case .owned:
            withAnimation(FermentTheme.Animation.snapSpring) {
                appState.equipFlair(id: flair.id)
            }
        default: break
        }
    }

    // MARK: - Boosts Tab

    @ViewBuilder
    private var boostsContent: some View {
        ForEach(Array(ShopCatalog.boosts.enumerated()), id: \.element.id) { i, boost in
            let owned = appState.profile.ownedBoosts[boost.id, default: 0]
            let isActive = appState.profile.activeBoosts.contains { $0.boostId == boost.id && !$0.isExpired }
            let canAfford = appState.profile.totalPoints >= boost.cost

            BoostCard(
                boost: boost,
                ownedCount: owned,
                isActive: isActive,
                canAfford: canAfford,
                onBuy: {
                    pendingPurchase = PendingPurchase(
                        name: boost.name, icon: boost.icon, color: boost.color, cost: boost.cost
                    ) {
                        _ = appState.purchaseBoost(boost)
                    }
                },
                onActivate: {
                    withAnimation(FermentTheme.Animation.snapSpring) {
                        appState.activateBoost(boost)
                    }
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
            )
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .animation(FermentTheme.Animation.inflateSpring.delay(Double(i) * 0.05), value: appeared)
        }
    }

    // MARK: - Helpers

    private func itemState(purchased: Bool, equipped: Bool, cost: Int) -> ShopItemState {
        if equipped { return .equipped }
        if purchased { return .owned }
        if appState.profile.totalPoints >= cost { return .purchasable }
        return .locked
    }
}

// MARK: - Boost Card (special layout for consumables)

private struct BoostCard: View {
    let boost: Boost
    let ownedCount: Int
    let isActive: Bool
    let canAfford: Bool
    var onBuy: () -> Void
    var onActivate: () -> Void

    @State private var isPressed = false

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                Circle()
                    .fill(boost.color.opacity(0.15))
                    .frame(width: 50, height: 50)
                Circle()
                    .fill(boost.color.opacity(0.25))
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .frame(width: 44, height: 44)
                    .shadow(color: boost.color.opacity(0.25), radius: 6, x: 2, y: 2)
                    .shadow(color: .white.opacity(0.7), radius: 6, x: -2, y: -2)
                Image(systemName: boost.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(boost.color)
                    .symbolRenderingMode(.hierarchical)
            }

            // Info
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(boost.name)
                        .font(FermentTheme.Typography.headingFallback(15))
                        .foregroundColor(FermentTheme.Colors.secondary)
                    if ownedCount > 0 {
                        Text("\u{00d7}\(ownedCount)")
                            .font(FermentTheme.Typography.microCopyFallback(11))
                            .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(FermentTheme.Colors.secondary.opacity(0.08)))
                    }
                }
                Text(boost.description)
                    .font(FermentTheme.Typography.bodyFallback(12))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.45))
                    .lineLimit(2)
                if isActive {
                    Text("ACTIVE")
                        .font(FermentTheme.Typography.microCopyFallback(9))
                        .kerning(1)
                        .foregroundColor(FermentTheme.Colors.completed)
                        .padding(.top, 1)
                }
            }

            Spacer()

            // Actions
            VStack(spacing: 6) {
                // Buy button
                Button {
                    onBuy()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 9))
                        Text("\(boost.cost)")
                            .font(FermentTheme.Typography.microCopyFallback(11))
                    }
                    .foregroundColor(canAfford ? .white : FermentTheme.Colors.secondary.opacity(0.3))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(canAfford ? FermentTheme.Colors.secondary : Color(hex: "#E8E8E8")))
                }
                .buttonStyle(.plain)
                .disabled(!canAfford)

                // Activate button (if owned and not active)
                if ownedCount > 0 && !isActive {
                    Button {
                        onActivate()
                    } label: {
                        Text("Use")
                            .font(FermentTheme.Typography.microCopyFallback(11))
                            .foregroundColor(boost.color)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().stroke(boost.color.opacity(0.5), lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .shadow(color: FermentTheme.Shadow.outerColor, radius: 8, x: 3, y: 3)
                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 8, x: -3, y: -3)
        )
        .overlay(
            isActive
                ? RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(FermentTheme.Colors.completed.opacity(0.5), lineWidth: 2)
                : nil
        )
        .opacity(canAfford || ownedCount > 0 ? 1.0 : 0.6)
    }
}

// MARK: - Pending Purchase

struct PendingPurchase: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let cost: Int
    let action: () -> Void
}
