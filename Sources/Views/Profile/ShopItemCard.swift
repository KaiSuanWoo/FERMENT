import SwiftUI

/// State of a shop item from the user's perspective.
enum ShopItemState {
    case locked       // Can't afford
    case purchasable  // Can buy
    case owned        // Bought but not equipped
    case equipped     // Active
}

/// Reusable claymorphic card for a single shop item.
struct ShopItemCard: View {
    let icon: String
    let name: String
    let description: String
    let cost: Int
    let color: Color
    let state: ShopItemState
    var previewContent: AnyView? = nil
    var onTap: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 14) {
                // Icon circle
                ZStack {
                    Circle()
                        .fill(color.opacity(state == .locked ? 0.08 : 0.15))
                        .frame(width: 50, height: 50)
                    Circle()
                        .fill(color.opacity(state == .locked ? 0.12 : 0.25))
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                        .frame(width: 44, height: 44)
                        .shadow(color: color.opacity(0.25), radius: 6, x: 2, y: 2)
                        .shadow(color: .white.opacity(0.7), radius: 6, x: -2, y: -2)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(color)
                        .symbolRenderingMode(.hierarchical)
                }

                // Info
                VStack(alignment: .leading, spacing: 3) {
                    Text(name)
                        .font(FermentTheme.Typography.headingFallback(15))
                        .foregroundColor(FermentTheme.Colors.secondary)
                    Text(description)
                        .font(FermentTheme.Typography.bodyFallback(12))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.45))
                        .lineLimit(2)

                    // Optional preview content (e.g. theme color dots)
                    if let previewContent {
                        previewContent
                    }
                }

                Spacer()

                // Action badge
                actionBadge
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: FermentTheme.Shadow.outerColor, radius: 8, x: 3, y: 3)
                    .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 8, x: -3, y: -3)
            )
            .overlay(
                state == .equipped
                    ? RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(FermentTheme.Colors.completed.opacity(0.5), lineWidth: 2)
                    : nil
            )
            .opacity(state == .locked ? 0.6 : 1.0)
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(state == .locked)
        ._onButtonGesture(pressing: { pressing in
            withAnimation(FermentTheme.Animation.snapSpring) { isPressed = pressing }
        }, perform: {})
    }

    @ViewBuilder
    private var actionBadge: some View {
        switch state {
        case .locked:
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.system(size: 10))
                Text("\(cost)")
                    .font(FermentTheme.Typography.microCopyFallback(12))
            }
            .foregroundColor(FermentTheme.Colors.secondary.opacity(0.3))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(Color(hex: "#E8E8E8")))

        case .purchasable:
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.system(size: 10))
                Text("\(cost)")
                    .font(FermentTheme.Typography.microCopyFallback(12))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(FermentTheme.Colors.secondary))

        case .owned:
            Text("Equip")
                .font(FermentTheme.Typography.microCopyFallback(12))
                .foregroundColor(FermentTheme.Colors.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    Capsule()
                        .stroke(FermentTheme.Colors.secondary.opacity(0.4), lineWidth: 1.5)
                )

        case .equipped:
            HStack(spacing: 4) {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                Text("ON")
                    .font(FermentTheme.Typography.microCopyFallback(11))
                    .kerning(1)
            }
            .foregroundColor(FermentTheme.Colors.completed)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(FermentTheme.Colors.completed.opacity(0.12))
            )
        }
    }
}
