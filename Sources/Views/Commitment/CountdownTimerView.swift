import SwiftUI

/// Countdown timer for committed goals.
/// Uses TimelineView ticking every second. Goes negative when overdue.
struct CountdownTimerView: View {
    let deadline: Date
    var isOverdue: Bool { Date() > deadline }
    @Environment(\.resolvedConnector) private var resolvedConnector

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = deadline.timeIntervalSince(context.date)
            let absRemaining = abs(remaining)
            let overdue = remaining < 0

            HStack(spacing: 6) {
                Image(systemName: overdue ? "exclamationmark.circle.fill" : "clock.fill")
                    .font(.system(size: 13, weight: .semibold))

                if overdue {
                    Text("OVERDUE +\(formatDuration(absRemaining))")
                        .font(FermentTheme.Typography.microCopyFallback(12))
                        .kerning(1)
                } else {
                    Text(formatDuration(absRemaining))
                        .font(FermentTheme.Typography.bodyFallback(13))
                }
            }
            .foregroundColor(overdue ? FermentTheme.Colors.urgency : FermentTheme.Colors.secondary.opacity(0.7))
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(overdue ? FermentTheme.Colors.urgency.opacity(0.1) : resolvedConnector.opacity(0.6))
            )
            .animation(.easeInOut(duration: 1.0), value: overdue)
        }
    }

    private func formatDuration(_ interval: TimeInterval) -> String {
        let totalSeconds = Int(interval)
        let days = totalSeconds / 86400
        let hours = (totalSeconds % 86400) / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if days > 0 {
            return "\(days)d \(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
}
