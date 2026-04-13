import SwiftUI

/// Archive — lists completed roadmaps with stats and on-time badges.
struct ArchiveView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.resolvedAccent) private var accent
    @Environment(\.resolvedBackground) private var resolvedBackground
    @State private var appeared = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            if appState.archivedGoals.isEmpty {
                emptyState
            } else {
                VStack(spacing: 16) {
                    Spacer().frame(height: 8)
                    ForEach(Array(appState.archivedGoals.enumerated()), id: \.element.id) { i, goal in
                        archivedCard(goal: goal, index: i)
                    }
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .background(resolvedBackground.ignoresSafeArea())
        .navigationTitle("Archived Maps")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                appeared = true
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer().frame(height: 80)
            Image(systemName: "archivebox")
                .font(.system(size: 40))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.25))
            Text("No archived maps yet")
                .font(FermentTheme.Typography.bodyFallback(16))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
            Text("Complete a roadmap to see it here")
                .font(FermentTheme.Typography.bodyFallback(13))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.3))
        }
        .frame(maxWidth: .infinity)
    }

    private func archivedCard(goal: Goal, index: Int) -> some View {
        let wasOnTime: Bool = {
            guard let deadline = goal.deadline, let completedAt = goal.completedAt else { return false }
            return completedAt <= deadline
        }()

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(goal.title)
                    .font(FermentTheme.Typography.headingFallback(17))
                    .foregroundColor(FermentTheme.Colors.secondary)
                Spacer()
                if wasOnTime {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.badge.checkmark.fill")
                            .font(.system(size: 12))
                        Text("On Time")
                            .font(FermentTheme.Typography.microCopyFallback(10))
                            .kerning(1)
                    }
                    .foregroundColor(FermentTheme.Colors.completed)
                }
            }

            HStack(spacing: 16) {
                Label("\(goal.steps.count) steps", systemImage: "circle.fill")
                    .font(FermentTheme.Typography.bodyFallback(12))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))

                Label("\(goal.pointsEarned) pts", systemImage: "star.fill")
                    .font(FermentTheme.Typography.bodyFallback(12))
                    .foregroundColor(accent)

                Spacer()

                if let date = goal.completedAt {
                    Text(date, style: .date)
                        .font(FermentTheme.Typography.bodyFallback(11))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.35))
                }
            }
        }
        .padding(18)
        .claymorphic()
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 12)
        .animation(
            FermentTheme.Animation.inflateSpring.delay(Double(index) * 0.06),
            value: appeared
        )
    }
}
