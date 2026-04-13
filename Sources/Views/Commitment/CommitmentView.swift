import SwiftUI

/// Lock-in sheet — user commits to their roadmap with a deadline.
/// Duration pills reduce decision fatigue; custom DatePicker available.
struct CommitmentView: View {
    let goal: Goal
    var onCommit: (Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedPreset: DurationPreset? = .oneWeek
    @State private var customDate: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var showCustomPicker = false
    @State private var appeared = false

    enum DurationPreset: String, CaseIterable, Identifiable {
        case oneDay = "1 Day"
        case threeDays = "3 Days"
        case oneWeek = "1 Week"
        case twoWeeks = "2 Weeks"
        case oneMonth = "1 Month"
        case custom = "Custom"

        var id: String { rawValue }

        func deadline(from now: Date = Date()) -> Date? {
            let cal = Calendar.current
            switch self {
            case .oneDay:   return cal.date(byAdding: .day, value: 1, to: now)
            case .threeDays: return cal.date(byAdding: .day, value: 3, to: now)
            case .oneWeek:  return cal.date(byAdding: .weekOfYear, value: 1, to: now)
            case .twoWeeks: return cal.date(byAdding: .weekOfYear, value: 2, to: now)
            case .oneMonth: return cal.date(byAdding: .month, value: 1, to: now)
            case .custom:   return nil
            }
        }
    }

    private var resolvedDeadline: Date {
        if selectedPreset == .custom {
            return customDate
        }
        return selectedPreset?.deadline() ?? customDate
    }

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 36, height: 4)
                .padding(.top, 12)

            Spacer().frame(height: 24)

            // Header
            Image(systemName: "lock.fill")
                .font(.system(size: 28))
                .foregroundColor(FermentTheme.Colors.secondary)
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared ? 1 : 0.5)

            Spacer().frame(height: 12)

            Text("Lock In Your Plan")
                .font(FermentTheme.Typography.headingFallback(22))
                .foregroundColor(FermentTheme.Colors.secondary)
                .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 6)

            Text("No plan B. You've got this.")
                .font(FermentTheme.Typography.bodyFallback(14))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 8)

            // Goal summary
            HStack(spacing: 6) {
                Image(systemName: "map.fill")
                    .font(.system(size: 12))
                Text(goal.title)
                    .font(FermentTheme.Typography.bodyFallback(13))
                Text("·")
                Text("\(goal.steps.count) steps")
                    .font(FermentTheme.Typography.bodyFallback(13))
            }
            .foregroundColor(FermentTheme.Colors.secondary.opacity(0.55))
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 24)

            // Duration pills
            Text("SET YOUR TIMEFRAME")
                .font(FermentTheme.Typography.microCopyFallback(10))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                .kerning(1.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)
                .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 10)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 10) {
                ForEach(DurationPreset.allCases) { preset in
                    let isSelected = selectedPreset == preset
                    Button {
                        withAnimation(FermentTheme.Animation.snapSpring) {
                            selectedPreset = preset
                            showCustomPicker = preset == .custom
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Text(preset.rawValue)
                            .font(FermentTheme.Typography.bodyFallback(13))
                            .foregroundColor(isSelected ? .white : FermentTheme.Colors.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(isSelected ? FermentTheme.Colors.secondary : Color.white)
                                    .shadow(color: FermentTheme.Shadow.outerColor, radius: 4, x: 2, y: 2)
                                    .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 4, x: -2, y: -2)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 28)
            .opacity(appeared ? 1 : 0)

            // Custom date picker
            if showCustomPicker {
                DatePicker(
                    "Deadline",
                    selection: $customDate,
                    in: Date()...,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.compact)
                .labelsHidden()
                .tint(FermentTheme.Colors.secondary)
                .padding(.horizontal, 28)
                .padding(.top, 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            Spacer()

            // Deadline preview
            Text("Deadline: \(resolvedDeadline, style: .date)")
                .font(FermentTheme.Typography.bodyFallback(13))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.6))
                .padding(.bottom, 12)
                .opacity(appeared ? 1 : 0)

            // CTA
            Button {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onCommit(resolvedDeadline)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 15, weight: .semibold))
                    Text("I'm Locked In")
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

            Spacer().frame(height: 28)
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.05)) {
                appeared = true
            }
        }
    }
}
