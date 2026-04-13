import SwiftUI

/// The Ferment — the persistent map view showing all goals and their micro-step nodes
/// connected by animated dashed S-curve paths. This is the app's home screen.
struct DungeonView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.resolvedAccent) private var accent
    @Environment(\.resolvedBackground) private var resolvedBackground
    @Environment(\.resolvedConnector) private var resolvedConnector
    @State private var selectedGoalIndex: Int = 0
    @State private var selectedStep: (goal: Goal, step: MicroStep, stepIndex: Int, doneDisabled: Bool)? = nil
    @State private var showNavigator = false
    @State private var showHelp = false
    @State private var showCommitment = false
    @State private var showDeletionConfirmation: (goalId: UUID, stepId: UUID, stepText: String)? = nil
    @State private var showCelebration: Goal? = nil
    @State private var isEditingMode = false
    @State private var isReordering = false
    @State private var fabScale: CGFloat = 0.1
    @State private var contentAppeared = false

    private var goals: [Goal] { appState.activeGoals }

    private var selectedGoal: Goal? {
        goals.indices.contains(selectedGoalIndex) ? goals[selectedGoalIndex] : nil
    }

    private var overdueFlag: Bool {
        selectedGoal?.isOverdue ?? false
    }

    /// Drafting goals are always in edit mode so users can freely shape the map before locking in.
    private var effectiveEditingMode: Bool {
        selectedGoal?.phase == .drafting || isEditingMode
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            (overdueFlag ? FermentTheme.Colors.urgencyBackground : resolvedBackground)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 1.0), value: overdueFlag)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    BrewMapHeader(
                        goals: goals,
                        selectedIndex: selectedGoalIndex,
                        showHelp: $showHelp,
                        onSelect: { index in
                            withAnimation(FermentTheme.Animation.spring) {
                                selectedGoalIndex = index
                                contentAppeared = false
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                withAnimation(FermentTheme.Animation.inflateSpring) {
                                    contentAppeared = true
                                }
                            }
                        },
                        onRename: { newName in
                            if let goal = selectedGoal {
                                appState.renameGoal(id: goal.id, title: newName)
                            }
                        }
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 8)
                    .opacity(contentAppeared ? 1 : 0)
                    .offset(y: contentAppeared ? 0 : -12)

                    // Countdown timer for committed goals
                    if let goal = selectedGoal, goal.phase == .committed, let deadline = goal.deadline {
                        CountdownTimerView(deadline: deadline)
                            .padding(.horizontal, 24)
                            .padding(.top, 4)
                            .transition(.scale.combined(with: .opacity))
                            .onAppear {
                                // Apply one-time overdue penalty if needed
                                if goal.isOverdue && !goal.overduePenaltyApplied {
                                    appState.applyOverduePenalty(goalId: goal.id)
                                }
                            }
                            .onChange(of: goal.isOverdue) { _, isNowOverdue in
                                if isNowOverdue && !goal.overduePenaltyApplied {
                                    appState.applyOverduePenalty(goalId: goal.id)
                                }
                            }
                    }

                    // Edit mode hint
                    if effectiveEditingMode {
                        HStack(spacing: 6) {
                            Image(systemName: "hand.draw.fill")
                                .font(.system(size: 12, weight: .semibold))
                            Text("Tap to edit · Hold & drag to reorder")
                                .font(FermentTheme.Typography.bodyFallback(12))
                        }
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.55))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(resolvedConnector.opacity(0.7))
                        )
                        .padding(.horizontal, 24)
                        .padding(.top, 4)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .animation(FermentTheme.Animation.snapSpring, value: effectiveEditingMode)
                    }

                    if let goal = selectedGoal {
                        GoalChain(
                            goal: goal,
                            appeared: contentAppeared,
                            appearDelay: 0,
                            isEditingMode: effectiveEditingMode,
                            isReordering: $isReordering,
                            onNodeTap: { step, stepIndex in
                                selectedStep = (goal, step, stepIndex, goal.phase == .drafting)
                            },
                            onInsertStep: { afterIndex in
                                withAnimation(FermentTheme.Animation.spring) {
                                    appState.insertStep(goalId: goal.id, afterIndex: afterIndex)
                                }
                            },
                            onRemoveStep: { (idx: Int) in
                                if goal.phase == .committed {
                                    let step = goal.steps[idx]
                                    showDeletionConfirmation = (goal.id, step.id, step.text)
                                } else {
                                    withAnimation(FermentTheme.Animation.spring) {
                                        appState.removeStepFree(goalId: goal.id, stepId: goal.steps[idx].id)
                                    }
                                }
                            },
                            onMoveStep: { from, to in
                                appState.moveStep(goalId: goal.id, from: from, to: to)
                            }
                        )
                        .padding(.top, 24)
                    }

                    Spacer(minLength: 160)
                }
            }
            .scrollDisabled(isReordering)
            .environment(\.isOverdue, overdueFlag)

            // FABs
            VStack(spacing: 14) {
                // Pencil FAB — edit mode toggle (only shown for committed goals)
                if selectedGoal?.phase != .drafting {
                    Button {
                        withAnimation(FermentTheme.Animation.snapSpring) {
                            isEditingMode.toggle()
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isEditingMode ? FermentTheme.Colors.secondary : Color.white)
                                .overlay(Circle().stroke(isEditingMode ? Color.white : resolvedConnector, lineWidth: 2))
                                .frame(width: 46, height: 46)
                                .shadow(color: FermentTheme.Shadow.outerColor, radius: 8, x: 3, y: 3)
                                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 8, x: -3, y: -3)
                            Image(systemName: "pencil")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(isEditingMode ? .white : FermentTheme.Colors.secondary)
                        }
                    }
                    .scaleEffect(fabScale)
                }

                // Plus FAB — add new roadmap
                Button {
                    showNavigator = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(accent)
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            .frame(width: FermentTheme.Shape.fabSize, height: FermentTheme.Shape.fabSize)
                            .shadow(color: FermentTheme.Shadow.outerColor, radius: 10, x: 4, y: 4)
                            .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 10, x: -4, y: -4)
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(FermentTheme.Colors.secondary)
                    }
                }
                .scaleEffect(fabScale)
            }
            .padding(.trailing, 24)
            .padding(.bottom, 36)

            // Companion pet — bottom-left
            CompanionView()
                .padding(.leading, 24)
                .padding(.bottom, 36)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .overlay(alignment: .bottom) {
            if let goal = selectedGoal, goal.phase == .drafting {
                Button {
                    showCommitment = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Lock In")
                            .font(FermentTheme.Typography.bodyFallback(16))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(FermentTheme.Colors.secondary)
                            .shadow(color: FermentTheme.Shadow.outerColor, radius: 10, x: 4, y: 4)
                            .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 10, x: -4, y: -4)
                    )
                }
                .buttonStyle(.plain)
                .padding(.bottom, 36)
                .scaleEffect(fabScale)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(FermentTheme.Animation.spring, value: selectedGoal?.phase)
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                contentAppeared = true
            }
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.35)) {
                fabScale = 1.0
            }
        }
        .onChange(of: appState.pendingGoalId) { _, id in
            guard let id, let index = goals.firstIndex(where: { $0.id == id }) else { return }
            withAnimation(FermentTheme.Animation.spring) {
                selectedGoalIndex = index
                contentAppeared = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                withAnimation(FermentTheme.Animation.inflateSpring) { contentAppeared = true }
            }
            appState.pendingGoalId = nil
        }
        .fullScreenCover(isPresented: $showNavigator) {
            NavigatorView { newGoalTitle in
                showNavigator = false
                let newGoal = Goal(
                    title: newGoalTitle,
                    steps: [
                        MicroStep(text: "Take one small step", state: .active),
                        MicroStep(text: "Keep going", state: .pending),
                        MicroStep(text: "Finish strong", state: .pending),
                    ],
                    paceLevel: 3
                )
                withAnimation(FermentTheme.Animation.spring) {
                    appState.addGoal(newGoal)
                    selectedGoalIndex = goals.count - 1
                }
            }
        }
        .sheet(isPresented: $showCommitment) {
            if let goal = selectedGoal {
                CommitmentView(goal: goal) { deadline in
                    withAnimation(FermentTheme.Animation.spring) {
                        appState.commitGoal(id: goal.id, deadline: deadline)
                    }
                    showCommitment = false
                }
                .presentationDetents([.fraction(0.7)])
                .presentationCornerRadius(FermentTheme.Shape.cardRadius)
                .presentationBackground(.ultraThinMaterial)
            }
        }
        .sheet(item: Binding(
            get: { showDeletionConfirmation.map { DeletionItem(goalId: $0.goalId, stepId: $0.stepId, stepText: $0.stepText) } },
            set: { _ in showDeletionConfirmation = nil }
        )) { item in
            DeletionConfirmationView(
                stepText: item.stepText,
                onConfirm: { reason in
                    withAnimation(FermentTheme.Animation.spring) {
                        appState.deleteStep(goalId: item.goalId, stepId: item.stepId, reason: reason)
                    }
                    showDeletionConfirmation = nil
                },
                onCancel: {
                    showDeletionConfirmation = nil
                }
            )
            .presentationDetents([.fraction(0.5)])
            .presentationCornerRadius(FermentTheme.Shape.cardRadius)
            .presentationBackground(.ultraThinMaterial)
        }
        .fullScreenCover(item: Binding(
            get: { showCelebration.map { CelebrationItem(goal: $0) } },
            set: { _ in showCelebration = nil }
        )) { item in
            CompletionCelebrationView(
                goal: item.goal,
                flairColors: appState.activeFlairColors,
                onArchive: {
                    withAnimation(FermentTheme.Animation.spring) {
                        appState.archiveGoal(id: item.goal.id)
                    }
                    showCelebration = nil
                    // Reset selection if archived goal was selected
                    if selectedGoalIndex >= goals.count {
                        selectedGoalIndex = max(0, goals.count - 1)
                    }
                }
            )
        }
        .sheet(isPresented: $showHelp) {
            HelpSheet()
                .presentationDetents([.fraction(0.6)])
                .presentationCornerRadius(FermentTheme.Shape.cardRadius)
                .presentationBackground(.ultraThinMaterial)
        }
        .sheet(item: Binding(
            get: { selectedStep.map { SelectedStepItem(goal: $0.goal, step: $0.step, stepIndex: $0.stepIndex, doneDisabled: $0.doneDisabled) } },
            set: { _ in selectedStep = nil }
        )) { item in
            MicroStepView(
                step: item.step,
                stepIndex: item.stepIndex,
                totalSteps: item.goal.steps.count,
                goalPhase: item.goal.phase,
                isDoneDisabled: item.doneDisabled,
                onDone: {
                    let goalId = item.goal.id
                    withAnimation(FermentTheme.Animation.spring) {
                        appState.completeStep(goalId: goalId, stepId: item.step.id)
                    }
                    selectedStep = nil
                    // Check if goal just completed
                    if let goal = appState.goals.first(where: { $0.id == goalId }), goal.phase == .completed {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            showCelebration = goal
                        }
                    }
                },
                onSkip: {
                    selectedStep = nil
                },
                onEdit: { newTitle, newNotes in
                    appState.editStep(goalId: item.goal.id, stepId: item.step.id, newTitle: newTitle, newNotes: newNotes)
                },
                onIconChange: { newIcon in
                    appState.editStepIcon(goalId: item.goal.id, stepId: item.step.id, icon: newIcon)
                },
                onRemove: {
                    if item.goal.phase == .committed {
                        selectedStep = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            showDeletionConfirmation = (item.goal.id, item.step.id, item.step.text)
                        }
                    } else {
                        withAnimation(FermentTheme.Animation.spring) {
                            appState.removeStepFree(goalId: item.goal.id, stepId: item.step.id)
                        }
                        selectedStep = nil
                    }
                }
            )
            .presentationDetents([.fraction(0.72)])
            .presentationCornerRadius(FermentTheme.Shape.cardRadius)
            .presentationBackground(.ultraThinMaterial)
        }
    }

}

// MARK: - Sheet Item Wrappers

private struct DeletionItem: Identifiable {
    let id = UUID()
    let goalId: UUID
    let stepId: UUID
    let stepText: String
}

private struct CelebrationItem: Identifiable {
    var id: UUID { goal.id }
    let goal: Goal
}

// MARK: - Header

private struct BrewMapHeader: View {
    let goals: [Goal]
    let selectedIndex: Int
    @Binding var showHelp: Bool
    let onSelect: (Int) -> Void
    let onRename: (String) -> Void

    private static let tips = [
        "Tap a node to start that step",
        "One step at a time — you've got this",
        "Completed nodes stay green forever",
        "Swipe down on a step to come back later",
        "Your map grows as you add goals",
        "Small steps, big progress",
    ]

    @State private var tipIndex: Int = Int.random(in: 0..<tips.count)
    @State private var isEditingName = false
    @State private var editingName = ""
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !goals.isEmpty {
                if isEditingName {
                    // Inline rename field
                    HStack(spacing: 8) {
                        TextField("Name your Roadmap", text: $editingName)
                            .font(FermentTheme.Typography.headingFallback(22))
                            .foregroundColor(FermentTheme.Colors.secondary)
                            .focused($nameFocused)
                            .onSubmit { commitRename() }

                        Button { commitRename() } label: {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 26))
                                .foregroundColor(FermentTheme.Colors.completed)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button { showHelp = true } label: {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.45))
                        }
                        .buttonStyle(.plain)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
                } else {
                    HStack(alignment: .center, spacing: 8) {
                        // Roadmap switcher — tap to switch, long-press to rename
                        Menu {
                            ForEach(Array(goals.enumerated()), id: \.element.id) { index, goal in
                                Button { onSelect(index) } label: {
                                    Label(goal.title, systemImage: index == selectedIndex ? "checkmark" : "map")
                                }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Text(goals[selectedIndex].title.isEmpty ? "Name your Roadmap" : goals[selectedIndex].title)
                                    .font(FermentTheme.Typography.headingFallback(22))
                                    .foregroundColor(goals[selectedIndex].title.isEmpty
                                        ? FermentTheme.Colors.secondary.opacity(0.4)
                                        : FermentTheme.Colors.secondary)
                                    .lineLimit(1)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                            }
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 0.5).onEnded { _ in
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                editingName = goals[selectedIndex].title
                                isEditingName = true
                                nameFocused = true
                            }
                        )

                        Spacer()

                        Button { showHelp = true } label: {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.45))
                        }
                        .buttonStyle(.plain)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
                }
            }

            TimelineView(.periodic(from: .now, by: 8)) { _ in
                Text(Self.tips[tipIndex % Self.tips.count])
                    .font(FermentTheme.Typography.bodyFallback(13))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.55))
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .id(tipIndex)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                tipIndex = (tipIndex + 1) % Self.tips.count
                            }
                        }
                    }
            }
        }
        .animation(FermentTheme.Animation.snapSpring, value: isEditingName)
    }

    private func commitRename() {
        let name = editingName.trimmingCharacters(in: .whitespaces)
        if !name.isEmpty { onRename(name) }
        nameFocused = false
        isEditingName = false
    }
}

// MARK: - Help Sheet

private struct HelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.resolvedAccent) private var accent

    private let tips: [(icon: String, text: String)] = [
        ("plus.circle.fill", "Tap + to add a new goal and speak it out loud"),
        ("mic.fill", "Hold the mic button and brain-dump your goal"),
        ("slider.horizontal.3", "Set your pace — how big each step should be"),
        ("map.fill", "Use the dropdown to switch between your roadmaps"),
        ("circle.fill", "Tap any node to open and work on that step"),
        ("pencil", "Tap the pencil to add, reorder, or remove steps"),
        ("checkmark.circle.fill", "Mark a step Done — your progress never resets"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 36, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 20)

            HStack {
                Text("How it works")
                    .font(FermentTheme.Typography.headingFallback(22))
                    .foregroundColor(FermentTheme.Colors.secondary)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(FermentTheme.Colors.secondary)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color.white)
                            .shadow(color: FermentTheme.Shadow.outerColor, radius: 4, x: 2, y: 2)
                            .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 4, x: -2, y: -2))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    ForEach(Array(tips.enumerated()), id: \.offset) { i, tip in
                        HStack(spacing: 14) {
                            Image(systemName: tip.icon)
                                .font(.system(size: 20))
                                .foregroundColor(accent)
                                .frame(width: 32)
                            Text(tip.text)
                                .font(FermentTheme.Typography.bodyFallback(14))
                                .foregroundColor(FermentTheme.Colors.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white)
                                .shadow(color: FermentTheme.Shadow.outerColor, radius: 6, x: 2, y: 2)
                                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 6, x: -2, y: -2)
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
}

// MARK: - Node Center Preference Key

private struct NodeCenterKey: PreferenceKey {
    static var defaultValue: [Int: CGPoint] = [:]
    static func reduce(value: inout [Int: CGPoint], nextValue: () -> [Int: CGPoint]) {
        value.merge(nextValue()) { _, new in new }
    }
}

// MARK: - Goal Chain

private struct GoalChain: View {
    let goal: Goal
    var appeared: Bool
    var appearDelay: Double
    var isEditingMode: Bool
    @Binding var isReordering: Bool
    var onNodeTap: (MicroStep, Int) -> Void
    var onInsertStep: (Int) -> Void  // afterIndex (-1 = before first)
    var onRemoveStep: (Int) -> Void
    var onMoveStep: (Int, Int) -> Void  // (from, to)

    @Environment(\.isOverdue) private var isOverdue

    private static let insetPattern: [CGFloat] = [0, 15, 30, 8, 22, 35, 12, 28]
    private static func nodeInset(for index: Int) -> CGFloat {
        insetPattern[index % insetPattern.count]
    }

    // Approximate height of one node slot (node + label + connector gap)
    private let slotHeight: CGFloat = 160

    // Drag-to-reorder state
    @State private var liveSteps: [MicroStep] = []
    @State private var draggingId: UUID? = nil
    @State private var dragSourceIndex: Int = 0
    @State private var dragCurrentIndex: Int = 0
    @State private var dragResidualY: CGFloat = 0

    private var displaySteps: [MicroStep] {
        draggingId != nil ? liveSteps : goal.steps
    }

    var body: some View {
        let steps = displaySteps
        VStack(spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                let rightAligned = index % 2 == 0
                let inset = Self.nodeInset(for: index)
                let isDraggingThis = step.id == draggingId

                HStack {
                    if rightAligned { Spacer() }
                    NodeWithLabel(
                        step: step,
                        index: index,
                        rightAligned: rightAligned,
                        showRemove: isEditingMode && draggingId == nil,
                        interactionDisabled: isEditingMode,
                        onTap: { if draggingId == nil { onNodeTap(step, index) } },
                        onRemove: { onRemoveStep(index) }
                    )
                    if !rightAligned { Spacer() }
                }
                .padding(.horizontal, 40)
                .padding(rightAligned ? .trailing : .leading, inset)
                .offset(y: isDraggingThis ? dragResidualY : 0)
                .scaleEffect(isDraggingThis ? 1.06 : (appeared ? 1 : 0.4))
                .opacity(appeared ? 1 : 0)
                .zIndex(isDraggingThis ? 10 : 0)
                .shadow(
                    color: isDraggingThis ? FermentTheme.Shadow.outerColor.opacity(0.5) : .clear,
                    radius: isDraggingThis ? 24 : 0, x: 0, y: 8
                )
                .animation(
                    FermentTheme.Animation.inflateSpring
                        .delay(appearDelay + Double(index) * 0.06),
                    value: appeared
                )
                .animation(FermentTheme.Animation.snapSpring, value: draggingId)
                .gesture(isEditingMode ? reorderDragGesture(stepId: step.id, index: index) : nil)

                // Spacer between nodes for connector height
                if index < steps.count - 1 {
                    Color.clear.frame(height: 56)
                }
            }
        }
        .coordinateSpace(name: "goalChain")
        .backgroundPreferenceValue(NodeCenterKey.self) { centers in
            ConnectorCanvas(
                centers: centers,
                stepCount: steps.count,
                appeared: appeared,
                appearDelay: appearDelay,
                isOverdue: isOverdue
            )
            .allowsHitTesting(false)
        }
        .overlayPreferenceValue(NodeCenterKey.self) { centers in
            if isEditingMode && draggingId == nil {
                ConnectorInsertButtons(
                    centers: centers,
                    stepCount: steps.count,
                    onInsertStep: onInsertStep
                )
            }
        }
        .padding(.bottom, 32)
        .animation(FermentTheme.Animation.spring, value: isEditingMode)
        .animation(FermentTheme.Animation.snapSpring, value: liveSteps.map { $0.id })
    }

    private func reorderDragGesture(stepId: UUID, index: Int) -> some Gesture {
        LongPressGesture(minimumDuration: 0.3)
            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .global))
            .onChanged { value in
                switch value {
                case .second(true, let drag):
                    if draggingId == nil {
                        liveSteps = goal.steps
                        draggingId = stepId
                        dragSourceIndex = index
                        dragCurrentIndex = index
                        dragResidualY = 0
                        isReordering = true
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }

                    guard let drag = drag else { return }
                    let totalY = drag.translation.height
                    let targetIndex = max(0, min(liveSteps.count - 1,
                        dragSourceIndex + Int((totalY / slotHeight).rounded())))

                    while dragCurrentIndex < targetIndex {
                        let ci = dragCurrentIndex
                        withAnimation(FermentTheme.Animation.snapSpring) {
                            liveSteps.swapAt(ci, ci + 1)
                        }
                        dragCurrentIndex += 1
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                    while dragCurrentIndex > targetIndex {
                        let ci = dragCurrentIndex
                        withAnimation(FermentTheme.Animation.snapSpring) {
                            liveSteps.swapAt(ci, ci - 1)
                        }
                        dragCurrentIndex -= 1
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }

                    dragResidualY = totalY - CGFloat(dragCurrentIndex - dragSourceIndex) * slotHeight
                default:
                    break
                }
            }
            .onEnded { _ in
                guard draggingId != nil else { return }
                let from = dragSourceIndex
                let to = dragCurrentIndex
                if from != to { onMoveStep(from, to) }
                withAnimation(FermentTheme.Animation.snapSpring) {
                    dragResidualY = 0
                    draggingId = nil
                }
                isReordering = false
                liveSteps = []
                dragSourceIndex = 0
                dragCurrentIndex = 0
            }
    }
}

// MARK: - Insert Node Button

private struct InsertNodeButton: View {
    var onTap: () -> Void
    @State private var pressed = false

    var body: some View {
        Button {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onTap()
        } label: {
            ZStack {
                Circle()
                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.35))
                    .frame(width: 32, height: 32)
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
            }
        }
        .buttonStyle(.plain)
        .frame(height: 40)
    }
}

// MARK: - Node with Label

private struct NodeWithLabel: View {
    let step: MicroStep
    let index: Int
    let rightAligned: Bool
    let showRemove: Bool
    var interactionDisabled: Bool = false
    let onTap: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: rightAligned ? .trailing : .leading, spacing: 6) {
            ZStack(alignment: rightAligned ? .topLeading : .topTrailing) {
                TaskNode(step: step, index: index, interactionDisabled: interactionDisabled, onTap: onTap)
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: NodeCenterKey.self,
                                value: [index: CGPoint(
                                    x: geo.frame(in: .named("goalChain")).midX,
                                    y: geo.frame(in: .named("goalChain")).midY
                                )]
                            )
                        }
                    )

                if showRemove {
                    Button {
                        let impact = UIImpactFeedbackGenerator(style: .medium)
                        impact.impactOccurred()
                        onRemove()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.red.opacity(0.75))
                            .background(Circle().fill(Color.white).frame(width: 14, height: 14))
                    }
                    .buttonStyle(.plain)
                    .offset(x: rightAligned ? -4 : 4, y: -4)
                    .transition(.scale.combined(with: .opacity))
                }
            }

            Text(step.text)
                .font(FermentTheme.Typography.bodyFallback(12))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.75))
                .multilineTextAlignment(rightAligned ? .trailing : .leading)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 140, alignment: rightAligned ? .trailing : .leading)
        }
    }
}

// MARK: - Connector Canvas (draws between real node centers)

private struct ConnectorCanvas: View {
    let centers: [Int: CGPoint]
    let stepCount: Int
    let appeared: Bool
    let appearDelay: Double
    var isOverdue: Bool = false
    @Environment(\.resolvedConnector) private var resolvedConnector

    var body: some View {
        let connectorColor = isOverdue ? FermentTheme.Colors.urgencyConnector : resolvedConnector
        TimelineView(.animation(minimumInterval: 1 / 20)) { timeline in
            Canvas { context, size in
                let elapsed = CGFloat(timeline.date.timeIntervalSinceReferenceDate)
                let phase = (elapsed * 8).truncatingRemainder(dividingBy: 24)

                for i in 0..<(stepCount - 1) {
                    guard let from = centers[i], let to = centers[i + 1] else { continue }

                    var path = Path()
                    path.move(to: from)
                    path.addCurve(
                        to: to,
                        control1: CGPoint(x: from.x, y: from.y + (to.y - from.y) * 0.45),
                        control2: CGPoint(x: to.x,   y: from.y + (to.y - from.y) * 0.55)
                    )

                    context.stroke(
                        path,
                        with: .color(connectorColor),
                        style: StrokeStyle(lineWidth: 9, lineCap: .round, dash: [12, 12], dashPhase: -phase)
                    )
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .animation(
            FermentTheme.Animation.spring.delay(appearDelay + 0.1),
            value: appeared
        )
        .animation(.easeInOut(duration: 1.0), value: isOverdue)
    }
}

// MARK: - Insert Buttons on Connector Midpoints

private struct ConnectorInsertButtons: View {
    let centers: [Int: CGPoint]
    let stepCount: Int
    var onInsertStep: (Int) -> Void

    private func bezierMid(from: CGPoint, to: CGPoint) -> CGPoint {
        let cp1 = CGPoint(x: from.x, y: from.y + (to.y - from.y) * 0.45)
        let cp2 = CGPoint(x: to.x,   y: from.y + (to.y - from.y) * 0.55)
        let t: CGFloat = 0.5
        let u: CGFloat = 0.5
        let x = u*u*u*from.x + 3*u*u*t*cp1.x + 3*u*t*t*cp2.x + t*t*t*to.x
        let y = u*u*u*from.y + 3*u*u*t*cp1.y + 3*u*t*t*cp2.y + t*t*t*to.y
        return CGPoint(x: x, y: y)
    }

    var body: some View {
        ZStack {
            ForEach(0..<max(0, stepCount - 1), id: \.self) { i in
                if let from = centers[i], let to = centers[i + 1] {
                    let mid = bezierMid(from: from, to: to)
                    InsertNodeButton { onInsertStep(i) }
                        .position(mid)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .allowsHitTesting(true)
    }
}

// MARK: - Sheet Item Wrapper

private struct SelectedStepItem: Identifiable {
    let id = UUID()
    let goal: Goal
    let step: MicroStep
    let stepIndex: Int
    let doneDisabled: Bool
}

#Preview {
    DungeonView()
        .environment(AppState())
}
