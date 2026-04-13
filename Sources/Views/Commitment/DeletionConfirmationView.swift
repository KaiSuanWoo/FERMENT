import SwiftUI

/// Deletion confirmation gate — requires typing a reason before removing a step
/// from a committed roadmap. Deducts points as friction against careless deletion.
struct DeletionConfirmationView: View {
    let stepText: String
    var onConfirm: (String) -> Void
    var onCancel: () -> Void

    @Environment(\.resolvedConnector) private var resolvedConnector
    @State private var reason: String = ""
    @State private var appeared = false
    @FocusState private var reasonFocused: Bool

    private var canConfirm: Bool {
        reason.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10
    }

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 36, height: 4)
                .padding(.top, 12)

            Spacer().frame(height: 24)

            // Warning icon
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 28))
                .foregroundColor(Color.red.opacity(0.7))
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared ? 1 : 0.5)

            Spacer().frame(height: 12)

            Text("Remove this step?")
                .font(FermentTheme.Typography.headingFallback(20))
                .foregroundColor(FermentTheme.Colors.secondary)
                .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 8)

            // Step being deleted
            Text("\"\(stepText)\"")
                .font(FermentTheme.Typography.bodyFallback(14))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.horizontal, 32)
                .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 6)

            // Points warning
            Text("This will deduct \(PointsConfig.stepDeletionPenalty) points")
                .font(FermentTheme.Typography.bodyFallback(13))
                .foregroundColor(Color.red.opacity(0.6))
                .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 20)

            // Reason field
            VStack(alignment: .leading, spacing: 6) {
                Text("WHY ARE YOU REMOVING THIS?")
                    .font(FermentTheme.Typography.microCopyFallback(10))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                    .kerning(1.5)

                ZStack(alignment: .topLeading) {
                    if reason.isEmpty {
                        Text("Type your reason (min 10 characters)…")
                            .font(FermentTheme.Typography.bodyFallback(13))
                            .foregroundColor(FermentTheme.Colors.secondary.opacity(0.3))
                            .padding(.top, 8)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $reason)
                        .font(FermentTheme.Typography.bodyFallback(13))
                        .foregroundColor(FermentTheme.Colors.secondary)
                        .scrollContentBackground(.hidden)
                        .focused($reasonFocused)
                        .frame(minHeight: 60, maxHeight: 80)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(resolvedConnector.opacity(0.5))
                )
            }
            .padding(.horizontal, 28)
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 20)

            // Buttons
            VStack(spacing: 10) {
                // Cancel (prominent)
                Button {
                    onCancel()
                } label: {
                    Text("Keep It")
                        .font(FermentTheme.Typography.bodyFallback(16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(FermentTheme.Colors.completed)
                                .overlay(Capsule().stroke(Color.white, lineWidth: 2))
                                .shadow(color: FermentTheme.Shadow.outerColor, radius: 6, x: 3, y: 3)
                                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 6, x: -3, y: -3)
                        )
                }
                .buttonStyle(.plain)

                // Confirm delete (gated)
                Button {
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                    onConfirm(reason.trimmingCharacters(in: .whitespacesAndNewlines))
                } label: {
                    Text("Remove Step (-\(PointsConfig.stepDeletionPenalty) pts)")
                        .font(FermentTheme.Typography.bodyFallback(14))
                        .foregroundColor(canConfirm ? Color.red.opacity(0.8) : Color.red.opacity(0.25))
                }
                .buttonStyle(.plain)
                .disabled(!canConfirm)
            }
            .padding(.horizontal, 28)
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 28)
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.05)) {
                appeared = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                reasonFocused = true
            }
        }
    }
}
