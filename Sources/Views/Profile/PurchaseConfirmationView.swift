import SwiftUI

/// "Spend X points on Y?" confirmation sheet.
struct PurchaseConfirmationView: View {
    let name: String
    let icon: String
    let color: Color
    let cost: Int
    let currentPoints: Int
    var onConfirm: () -> Void
    var onCancel: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 36, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 20)

            // Item preview
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 80, height: 80)
                Circle()
                    .fill(color.opacity(0.25))
                    .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                    .frame(width: 64, height: 64)
                    .shadow(color: color.opacity(0.3), radius: 10, x: 3, y: 3)
                    .shadow(color: .white.opacity(0.7), radius: 10, x: -3, y: -3)
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(color)
                    .symbolRenderingMode(.hierarchical)
            }
            .scaleEffect(appeared ? 1 : 0.6)
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 16)

            Text(name)
                .font(FermentTheme.Typography.headingFallback(20))
                .foregroundColor(FermentTheme.Colors.secondary)

            Spacer().frame(height: 20)

            // Cost summary
            HStack(spacing: 24) {
                VStack(spacing: 4) {
                    Text("COST")
                        .font(FermentTheme.Typography.microCopyFallback(9))
                        .kerning(1)
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(FermentTheme.Colors.primary)
                        Text("\(cost)")
                            .font(FermentTheme.Typography.headingFallback(20))
                            .foregroundColor(FermentTheme.Colors.secondary)
                    }
                }

                Rectangle()
                    .fill(FermentTheme.Colors.secondary.opacity(0.1))
                    .frame(width: 1, height: 36)

                VStack(spacing: 4) {
                    Text("BALANCE")
                        .font(FermentTheme.Typography.microCopyFallback(9))
                        .kerning(1)
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                    Text("\(currentPoints - cost)")
                        .font(FermentTheme.Typography.headingFallback(20))
                        .foregroundColor(
                            (currentPoints - cost) >= 0
                                ? FermentTheme.Colors.secondary
                                : FermentTheme.Colors.urgency
                        )
                }
            }
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 28)

            // Actions
            VStack(spacing: 10) {
                Button {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    onConfirm()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 13))
                        Text("Spend \(cost) points")
                            .font(FermentTheme.Typography.bodyFallback(16))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(FermentTheme.Colors.secondary)
                            .shadow(color: FermentTheme.Shadow.outerColor, radius: 8, x: 3, y: 3)
                            .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 8, x: -3, y: -3)
                    )
                }
                .buttonStyle(.plain)

                Button { onCancel() } label: {
                    Text("Cancel")
                        .font(FermentTheme.Typography.bodyFallback(14))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                        .underline()
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 28)
        }
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.05)) {
                appeared = true
            }
        }
    }
}
