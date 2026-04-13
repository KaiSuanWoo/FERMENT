import SwiftUI

/// Full-screen celebration overlay shown when all steps of a goal are completed.
/// Displays points earned and an Archive CTA.
struct CompletionCelebrationView: View {
    let goal: Goal
    var flairColors: [Color]? = nil
    var onArchive: () -> Void

    @Environment(\.resolvedAccent) private var accent
    @Environment(\.resolvedBackground) private var resolvedBackground
    @State private var appeared = false
    @State private var particlesVisible = false

    private var wasOnTime: Bool {
        guard let deadline = goal.deadline, let completedAt = goal.completedAt else { return false }
        return completedAt <= deadline
    }

    var body: some View {
        ZStack {
            resolvedBackground.ignoresSafeArea()

            // Simple particle celebration
            if particlesVisible {
                ForEach(0..<12, id: \.self) { i in
                    Circle()
                        .fill(particleColor(i))
                        .frame(width: CGFloat.random(in: 8...18), height: CGFloat.random(in: 8...18))
                        .offset(
                            x: CGFloat.random(in: -140...140),
                            y: appeared ? CGFloat.random(in: (-300)...(-80)) : 0
                        )
                        .opacity(appeared ? 0 : 0.8)
                        .animation(
                            .easeOut(duration: Double.random(in: 1.5...2.5))
                                .delay(Double.random(in: 0...0.4)),
                            value: appeared
                        )
                }
            }

            VStack(spacing: 0) {
                Spacer()

                // Checkmark badge
                ZStack {
                    Circle()
                        .fill(FermentTheme.Colors.completed)
                        .frame(width: 96, height: 96)
                        .shadow(color: FermentTheme.Colors.completed.opacity(0.4), radius: 20, x: 0, y: 8)
                    Image(systemName: "checkmark")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                }
                .scaleEffect(appeared ? 1 : 0.3)
                .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 24)

                Text("Map Complete!")
                    .font(FermentTheme.Typography.headingFallback(28))
                    .foregroundColor(FermentTheme.Colors.secondary)
                    .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 8)

                Text(goal.title)
                    .font(FermentTheme.Typography.bodyFallback(16))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.6))
                    .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 28)

                // Points summary card
                VStack(spacing: 10) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(accent)
                        Text("\(goal.pointsEarned) points earned")
                            .font(FermentTheme.Typography.bodyFallback(18))
                            .foregroundColor(FermentTheme.Colors.secondary)
                    }

                    if wasOnTime {
                        HStack(spacing: 6) {
                            Image(systemName: "clock.badge.checkmark.fill")
                                .font(.system(size: 14))
                            Text("Completed on time!")
                                .font(FermentTheme.Typography.bodyFallback(14))
                        }
                        .foregroundColor(FermentTheme.Colors.completed)
                    }

                    Text("\(goal.steps.count) steps completed")
                        .font(FermentTheme.Typography.bodyFallback(13))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.45))
                }
                .padding(24)
                .claymorphic()
                .padding(.horizontal, 40)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)

                Spacer()

                // Archive CTA
                Button {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    onArchive()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "archivebox.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Archive Map")
                            .font(FermentTheme.Typography.bodyFallback(17))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(FermentTheme.Colors.secondary)
                            .overlay(Capsule().stroke(Color.white, lineWidth: 2))
                            .shadow(color: FermentTheme.Shadow.outerColor, radius: 10, x: 4, y: 4)
                            .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 10, x: -4, y: -4)
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 28)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 16)

                Spacer().frame(height: 48)
            }
        }
        .onAppear {
            particlesVisible = true
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                appeared = true
            }
        }
    }

    private func particleColor(_ index: Int) -> Color {
        if let flairColors, !flairColors.isEmpty {
            return flairColors[index % flairColors.count]
        }
        let colors: [Color] = [
            accent,
            FermentTheme.Colors.completed,
            FermentTheme.Colors.tertiary,
            FermentTheme.Colors.connector,
            FermentTheme.Colors.secondary.opacity(0.5),
        ]
        return colors[index % colors.count]
    }
}
