import SwiftUI

/// Roadmaps — filterable list of all roadmaps.
/// Active rows are tappable to jump to the map. Active rows can be swiped to archive with a confirmation barrier.
struct RoadmapsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.resolvedBackground) private var resolvedBackground
    @Environment(\.resolvedConnector) private var resolvedConnector
    @Environment(\.resolvedAccent) private var accent

    enum Filter: String, CaseIterable {
        case active    = "Active"
        case completed = "Completed"
        case archived  = "Archived"
    }

    @State private var filter: Filter = .active
    @State private var appeared = false
    @State private var pendingArchive: Goal? = nil

    var onJumpToGoal: (UUID) -> Void

    private var filtered: [Goal] {
        switch filter {
        case .active:    return appState.goals.filter { $0.phase == .drafting || $0.phase == .committed }
        case .completed: return appState.goals.filter { $0.phase == .completed }
        case .archived:  return appState.goals.filter { $0.phase == .archived }
        }
    }

    var body: some View {
        ZStack {
            resolvedBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Roadmaps")
                        .font(FermentTheme.Typography.headingFallback(28))
                        .foregroundColor(FermentTheme.Colors.secondary)
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)

                // Filter pills
                HStack(spacing: 10) {
                    ForEach(Filter.allCases, id: \.self) { tab in
                        let selected = filter == tab
                        let pillColor: Color = {
                            guard selected else { return .white }
                            switch tab {
                            case .active:    return FermentTheme.Colors.secondary
                            case .completed: return FermentTheme.Colors.completed
                            case .archived:  return Color(hex: "#A0A0A0")
                            }
                        }()
                        Button {
                            withAnimation(FermentTheme.Animation.snapSpring) { filter = tab }
                        } label: {
                            Text(tab.rawValue)
                                .font(FermentTheme.Typography.bodyFallback(13))
                                .foregroundColor(selected ? .white : FermentTheme.Colors.secondary.opacity(0.6))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(pillColor)
                                        .shadow(color: FermentTheme.Shadow.outerColor, radius: selected ? 6 : 3, x: 2, y: 2)
                                        .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: selected ? 6 : 3, x: -2, y: -2)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)

                // List
                ScrollView(.vertical, showsIndicators: false) {
                    if filtered.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 14) {
                            ForEach(Array(filtered.enumerated()), id: \.element.id) { i, goal in
                                RoadmapRow(goal: goal)
                                    .opacity(appeared ? 1 : 0)
                                    .offset(y: appeared ? 0 : 14)
                                    .animation(
                                        FermentTheme.Animation.inflateSpring.delay(Double(i) * 0.05),
                                        value: appeared
                                    )
                                    .onTapGesture {
                                        if goal.phase == .drafting || goal.phase == .committed {
                                            onJumpToGoal(goal.id)
                                        }
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        if goal.phase == .drafting || goal.phase == .committed {
                                            Button(role: .destructive) {
                                                pendingArchive = goal
                                            } label: {
                                                Label("Archive", systemImage: "archivebox.fill")
                                            }
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                appeared = true
            }
        }
        .onChange(of: filter) { _, _ in
            appeared = false
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.05)) {
                appeared = true
            }
        }
        .sheet(item: $pendingArchive) { goal in
            ArchiveConfirmationSheet(goal: goal) {
                withAnimation(FermentTheme.Animation.spring) {
                    appState.archiveGoal(id: goal.id)
                }
                pendingArchive = nil
            } onCancel: {
                pendingArchive = nil
            }
            .presentationDetents([.fraction(0.55)])
            .presentationCornerRadius(FermentTheme.Shape.cardRadius)
            .presentationBackground(.ultraThinMaterial)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 60)
            Image(systemName: filter == .active ? "map" : filter == .completed ? "checkmark.seal" : "archivebox")
                .font(.system(size: 40))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.2))
            Text("No \(filter.rawValue.lowercased()) roadmaps")
                .font(FermentTheme.Typography.bodyFallback(16))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Row

private struct RoadmapRow: View {
    let goal: Goal
    @Environment(\.resolvedAccent) private var accent
    @Environment(\.resolvedConnector) private var resolvedConnector

    private var isArchived: Bool { goal.phase == .archived }
    private var isCompleted: Bool { goal.phase == .completed }

    private var progress: Double {
        guard !goal.steps.isEmpty else { return 0 }
        return Double(goal.steps.filter { $0.state == .completed }.count) / Double(goal.steps.count)
    }

    private var progressLabel: String {
        let done = goal.steps.filter { $0.state == .completed }.count
        return "\(done)/\(goal.steps.count) steps"
    }

    private var dateLabel: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .none
        let created = fmt.string(from: goal.createdAt)
        switch goal.phase {
        case .drafting:
            return "Created \(created)"
        case .committed:
            if let d = goal.deadline { return "Created \(created) · Due \(fmt.string(from: d))" }
            return "Created \(created)"
        case .completed, .archived:
            if let c = goal.completedAt { return "Created \(created) · Done \(fmt.string(from: c))" }
            return "Created \(created)"
        }
    }

    private var phaseBadge: (label: String, color: Color) {
        switch goal.phase {
        case .drafting:  return ("Draft", accent)
        case .committed: return (goal.isOverdue ? "Overdue" : "Active",
                                 goal.isOverdue ? FermentTheme.Colors.urgency : FermentTheme.Colors.tertiary)
        case .completed: return ("Done", FermentTheme.Colors.completed)
        case .archived:  return ("Archived", Color(hex: "#A0A0A0"))   // neutral grey
        }
    }

    private var cardBackground: Color {
        isArchived ? Color(hex: "#F0F0F0") : .white
    }

    private var textColor: Color {
        isArchived ? Color(hex: "#888888") : FermentTheme.Colors.secondary
    }

    private var progressTrackColor: Color {
        isArchived ? Color(hex: "#DDDDDD") : resolvedConnector
    }

    private var progressFillColors: [Color] {
        if isArchived { return [Color(hex: "#CCCCCC"), Color(hex: "#AAAAAA")] }
        return [FermentTheme.Colors.urgency, Color(hex: "#F5A623"), FermentTheme.Colors.completed]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Title + badge
            HStack(alignment: .top) {
                Text(goal.title.isEmpty ? "Untitled Roadmap" : goal.title)
                    .font(FermentTheme.Typography.headingFallback(16))
                    .foregroundColor(textColor)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(phaseBadge.label)
                    .font(FermentTheme.Typography.microCopyFallback(10))
                    .kerning(1)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(phaseBadge.color))
            }

            // Progress bar
            GeometryReader { geo in
                let filled = geo.size.width * CGFloat(progress)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(progressTrackColor)
                        .frame(height: 6)
                    // Full-width gradient clipped to progress width
                    LinearGradient(colors: progressFillColors, startPoint: .leading, endPoint: .trailing)
                        .frame(width: geo.size.width, height: 6)
                        .clipShape(Capsule())
                        .frame(width: max(6, filled), height: 6, alignment: .leading)
                        .clipped()
                        .animation(FermentTheme.Animation.snapSpring, value: progress)
                }
            }
            .frame(height: 6)

            // Meta row
            HStack {
                Text(progressLabel)
                    .font(FermentTheme.Typography.bodyFallback(12))
                    .foregroundColor(textColor.opacity(0.5))
                Spacer()
                Text(dateLabel)
                    .font(FermentTheme.Typography.bodyFallback(11))
                    .foregroundColor(textColor.opacity(0.4))
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(cardBackground)
                .shadow(
                    color: isArchived
                        ? Color.black.opacity(0.06)
                        : FermentTheme.Shadow.outerColor,
                    radius: isArchived ? 4 : 8,
                    x: isArchived ? 1 : 3,
                    y: isArchived ? 1 : 3
                )
                .shadow(
                    color: isArchived ? .clear : FermentTheme.Shadow.outerHighlightColor,
                    radius: 8, x: -3, y: -3
                )
        )
        .opacity(isArchived ? 0.8 : 1.0)
    }
}

// MARK: - Archive Confirmation Sheet

private struct ArchiveConfirmationSheet: View {
    let goal: Goal
    let onConfirm: () -> Void
    let onCancel: () -> Void

    @State private var confirmed = false

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 36, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 20)

            VStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color(hex: "#F0F0F0"))
                        .frame(width: 64, height: 64)
                    Image(systemName: "archivebox.fill")
                        .font(.system(size: 26))
                        .foregroundColor(Color(hex: "#A0A0A0"))
                }

                VStack(spacing: 6) {
                    Text("Archive this roadmap?")
                        .font(FermentTheme.Typography.headingFallback(20))
                        .foregroundColor(FermentTheme.Colors.secondary)
                        .multilineTextAlignment(.center)

                    Text("\"\(goal.title.isEmpty ? "Untitled Roadmap" : goal.title)\"")
                        .font(FermentTheme.Typography.bodyFallback(14))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                        .multilineTextAlignment(.center)
                }

                // Warning card
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#F5A623"))
                    Text("Archiving means you're no longer working on this. Your progress is saved but the roadmap leaves your active list. This can't be undone.")
                        .font(FermentTheme.Typography.bodyFallback(13))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(hex: "#FFF8EE"))
                )
                .padding(.horizontal, 4)

                // Confirm toggle
                Button {
                    withAnimation(FermentTheme.Animation.snapSpring) {
                        confirmed.toggle()
                    }
                } label: {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(confirmed ? FermentTheme.Colors.secondary : Color.white)
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(FermentTheme.Colors.secondary.opacity(0.4), lineWidth: 1.5))
                                .frame(width: 22, height: 22)
                            if confirmed {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        Text("I understand, archive this roadmap")
                            .font(FermentTheme.Typography.bodyFallback(14))
                            .foregroundColor(FermentTheme.Colors.secondary.opacity(0.7))
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 28)

            Spacer().frame(height: 24)

            // Actions
            VStack(spacing: 10) {
                Button {
                    guard confirmed else { return }
                    onConfirm()
                } label: {
                    Text("Archive Roadmap")
                        .font(FermentTheme.Typography.bodyFallback(16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(confirmed ? Color(hex: "#A0A0A0") : Color(hex: "#D0D0D0"))
                        )
                }
                .buttonStyle(.plain)
                .disabled(!confirmed)
                .animation(FermentTheme.Animation.snapSpring, value: confirmed)

                Button { onCancel() } label: {
                    Text("Keep working on it")
                        .font(FermentTheme.Typography.bodyFallback(14))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                        .underline()
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 32)
        }
    }
}

