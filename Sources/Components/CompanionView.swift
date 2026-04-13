import SwiftUI

/// A small companion pet that sits on the Map screen and delivers speech bubble encouragement.
/// Triggers: on appear (greeting), after step completion, 30s inactivity nudge, overdue empathy.
struct CompanionView: View {
    @Environment(AppState.self) private var appState

    @State private var bubbleText: String? = nil
    @State private var bubbleVisible = false
    @State private var idleTimer: Timer? = nil
    @State private var lastPointsSnapshot: Int = 0
    @State private var companionScale: CGFloat = 0.1
    @State private var breathing = false

    private var companion: Companion? {
        appState.activeCompanion
    }

    var body: some View {
        if let companion {
            VStack(spacing: 0) {
                // Speech bubble
                if bubbleVisible, let text = bubbleText {
                    Text(text)
                        .font(FermentTheme.Typography.bodyFallback(12))
                        .foregroundColor(FermentTheme.Colors.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white)
                                .shadow(color: FermentTheme.Shadow.outerColor, radius: 6, x: 2, y: 2)
                                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 6, x: -2, y: -2)
                        )
                        .overlay(alignment: .bottom) {
                            // Tail triangle
                            Triangle()
                                .fill(Color.white)
                                .frame(width: 12, height: 8)
                                .offset(y: 7)
                                .shadow(color: FermentTheme.Shadow.outerColor.opacity(0.3), radius: 2, x: 0, y: 2)
                        }
                        .transition(.scale(scale: 0.5).combined(with: .opacity))
                        .padding(.bottom, 6)
                }

                // Pet character
                ZStack {
                    Circle()
                        .fill(companion.color.opacity(0.2))
                        .frame(width: 56, height: 56)

                    Circle()
                        .fill(companion.color)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                        .frame(width: 46, height: 46)
                        .shadow(color: companion.color.opacity(0.3), radius: 8, x: 3, y: 3)
                        .shadow(color: .white.opacity(0.8), radius: 8, x: -3, y: -3)

                    Image(systemName: companion.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .symbolRenderingMode(.hierarchical)
                }
                .scaleEffect(breathing ? 1.05 : 1.0)
                .scaleEffect(companionScale)
            }
            .onAppear {
                lastPointsSnapshot = appState.profile.totalPoints

                // Entrance
                withAnimation(FermentTheme.Animation.inflateSpring.delay(0.3)) {
                    companionScale = 1.0
                }

                // Breathing idle
                withAnimation(
                    .easeInOut(duration: 2.0)
                    .repeatForever(autoreverses: true)
                    .delay(0.5)
                ) {
                    breathing = true
                }

                // Greeting after entrance
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    showBubble(companion.greetings.randomElement() ?? "Hey!")
                }

                startIdleTimer()
            }
            .onDisappear {
                idleTimer?.invalidate()
                idleTimer = nil
            }
            .onChange(of: appState.profile.totalPoints) { oldVal, newVal in
                if newVal > oldVal {
                    // Points went up = step or goal completed
                    showBubble(companion.completionMessages.randomElement() ?? "Nice!")
                    resetIdleTimer()
                }
            }
            .onChange(of: appState.activeGoals.first(where: { $0.isOverdue })?.id) { _, newOverdue in
                if newOverdue != nil {
                    showBubble(companion.overdueMessages.randomElement() ?? "We can still do this!")
                }
            }
            .onChange(of: appState.profile.activeCompanionId) { _, _ in
                // Swap animation
                withAnimation(FermentTheme.Animation.snapSpring) {
                    companionScale = 0.1
                }
                withAnimation(FermentTheme.Animation.inflateSpring.delay(0.15)) {
                    companionScale = 1.0
                }
            }
            .onTapGesture {
                // Tap companion for a random nudge
                showBubble(companion.nudgeMessages.randomElement() ?? "Hey!")
                resetIdleTimer()
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        }
    }

    // MARK: - Bubble Management

    private func showBubble(_ text: String) {
        bubbleText = text
        withAnimation(FermentTheme.Animation.inflateSpring) {
            bubbleVisible = true
        }

        // Auto-dismiss after 4 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(FermentTheme.Animation.snapSpring) {
                bubbleVisible = false
            }
        }
    }

    // MARK: - Idle Timer

    private func startIdleTimer() {
        idleTimer?.invalidate()
        idleTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { _ in
            guard let companion else { return }
            DispatchQueue.main.async {
                showBubble(companion.nudgeMessages.randomElement() ?? "Still here!")
            }
        }
    }

    private func resetIdleTimer() {
        startIdleTimer()
    }
}

// MARK: - Triangle Shape (speech bubble tail)

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
