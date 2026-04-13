import SwiftUI

/// Micro-Step — a focused bottom-sheet modal.
/// Shows ONE action step with editable title, notes, icon picker, Done/Skip/Remove actions.
struct MicroStepView: View {
    let step: MicroStep
    var stepIndex: Int
    var totalSteps: Int
    var goalPhase: GoalPhase
    var isDoneDisabled: Bool
    var onDone: () -> Void
    var onSkip: () -> Void
    var onEdit: (String, String) -> Void  // (newTitle, newNotes)
    var onIconChange: (String?) -> Void   // nil = reset to number
    var onRemove: () -> Void

    @Environment(\.resolvedConnector) private var resolvedConnector

    @State private var appeared = false
    @State private var doneScale: CGFloat = 1.0
    @State private var editingTitle: String
    @State private var editingNotes: String
    @State private var selectedIcon: String?
    @FocusState private var titleFocused: Bool
    @FocusState private var notesFocused: Bool

    private static let iconOptions: [(symbol: String, label: String)] = [
        ("number",           "Default"),
        ("star.fill",        "Star"),
        ("heart.fill",       "Heart"),
        ("bolt.fill",        "Bolt"),
        ("brain.head.profile", "Think"),
        ("book.fill",        "Read"),
        ("pencil",           "Write"),
        ("figure.walk",      "Walk"),
        ("cart.fill",        "Shop"),
        ("fork.knife",       "Eat"),
        ("house.fill",       "Home"),
        ("music.note",       "Music"),
        ("dumbbell.fill",    "Train"),
        ("gamecontroller.fill", "Play"),
    ]

    init(
        step: MicroStep,
        stepIndex: Int,
        totalSteps: Int,
        goalPhase: GoalPhase = .drafting,
        isDoneDisabled: Bool = false,
        onDone: @escaping () -> Void,
        onSkip: @escaping () -> Void,
        onEdit: @escaping (String, String) -> Void = { _, _ in },
        onIconChange: @escaping (String?) -> Void = { _ in },
        onRemove: @escaping () -> Void = {}
    ) {
        self.step = step
        self.stepIndex = stepIndex
        self.totalSteps = totalSteps
        self.goalPhase = goalPhase
        self.isDoneDisabled = isDoneDisabled
        self.onDone = onDone
        self.onSkip = onSkip
        self.onEdit = onEdit
        self.onIconChange = onIconChange
        self.onRemove = onRemove
        _editingTitle = State(initialValue: step.text)
        _editingNotes = State(initialValue: step.notes)
        _selectedIcon = State(initialValue: step.icon)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
            Capsule()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 36, height: 4)
                .padding(.top, 12)

            Spacer().frame(height: 20)

            // Step counter
            Text("STEP \(stepIndex + 1) OF \(totalSteps)")
                .font(FermentTheme.Typography.microCopyFallback(11))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.45))
                .kerning(2)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 8)

            Spacer().frame(height: 14)

            // Editable step title
            TextField("Step title", text: $editingTitle, axis: .vertical)
                .font(FermentTheme.Typography.headingFallback(20))
                .foregroundColor(FermentTheme.Colors.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .padding(.horizontal, 32)
                .focused($titleFocused)
                .onChange(of: editingTitle) { _, new in
                    onEdit(new, editingNotes)
                }
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared ? 1 : 0.9)

            Spacer().frame(height: 12)

            // Notes field
            ZStack(alignment: .topLeading) {
                if editingNotes.isEmpty {
                    Text("Add notes or reminders…")
                        .font(FermentTheme.Typography.bodyFallback(13))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.35))
                        .padding(.top, 8)
                        .padding(.leading, 4)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $editingNotes)
                    .font(FermentTheme.Typography.bodyFallback(13))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.7))
                    .scrollContentBackground(.hidden)
                    .focused($notesFocused)
                    .frame(minHeight: 44, maxHeight: 80)
                    .onChange(of: editingNotes) { _, new in
                        onEdit(editingTitle, new)
                    }
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(resolvedConnector.opacity(0.5))
            )
            .padding(.horizontal, 28)
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 16)

            // Icon picker (only shown for non-completed steps)
            if step.state != .completed {
                VStack(alignment: .leading, spacing: 8) {
                    Text("NODE ICON")
                        .font(FermentTheme.Typography.microCopyFallback(10))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                        .kerning(1.5)
                        .padding(.horizontal, 32)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Self.iconOptions, id: \.symbol) { option in
                                let isDefault = option.symbol == "number"
                                let isSelected = isDefault ? (selectedIcon == nil) : (selectedIcon == option.symbol)
                                Button {
                                    let newIcon: String? = isDefault ? nil : option.symbol
                                    selectedIcon = newIcon
                                    onIconChange(newIcon)
                                    let impact = UIImpactFeedbackGenerator(style: .light)
                                    impact.impactOccurred()
                                } label: {
                                    VStack(spacing: 4) {
                                        ZStack {
                                            Circle()
                                                .fill(isSelected ? FermentTheme.Colors.secondary : Color(hex: "#EBEBEB"))
                                                .frame(width: 40, height: 40)
                                                .shadow(color: FermentTheme.Shadow.outerColor.opacity(isSelected ? 0.5 : 0.3), radius: 4, x: 2, y: 2)
                                                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 4, x: -2, y: -2)
                                            if isDefault {
                                                Text("1")
                                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                                    .foregroundColor(isSelected ? .white : FermentTheme.Colors.secondary.opacity(0.5))
                                            } else {
                                                Image(systemName: option.symbol)
                                                    .font(.system(size: 15, weight: .semibold))
                                                    .foregroundColor(isSelected ? .white : FermentTheme.Colors.secondary.opacity(0.5))
                                            }
                                        }
                                        Text(option.label)
                                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                                            .foregroundColor(isSelected ? FermentTheme.Colors.secondary : FermentTheme.Colors.secondary.opacity(0.35))
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 28)
                    }
                }
                .opacity(appeared ? 1 : 0)
            }

            Spacer().frame(height: 20)

            // Done button
            VStack(spacing: 6) {
                Button {
                    guard !isDoneDisabled else { return }
                    titleFocused = false
                    notesFocused = false
                    withAnimation(FermentTheme.Animation.inflateSpring) { doneScale = 1.08 }
                    let impact = UINotificationFeedbackGenerator()
                    impact.notificationOccurred(.success)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(FermentTheme.Animation.snapSpring) { doneScale = 1.0 }
                        onDone()
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                        Text("Done!")
                            .font(FermentTheme.Typography.bodyFallback(18))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(FermentTheme.Colors.completed)
                            .overlay(Capsule().stroke(Color.white, lineWidth: 2))
                            .shadow(color: FermentTheme.Colors.completed.opacity(0.35), radius: 10, x: 4, y: 4)
                            .shadow(color: .white.opacity(0.8), radius: 10, x: -4, y: -4)
                    )
                    .scaleEffect(doneScale)
                    .opacity(isDoneDisabled ? 0.4 : 1.0)
                }
                .buttonStyle(.plain)
                .disabled(isDoneDisabled)

                if isDoneDisabled {
                    Text("Lock In your roadmap to mark steps done")
                        .font(FermentTheme.Typography.microCopyFallback(11))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 28)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 16)

            Spacer().frame(height: 12)

            // Bottom actions
            HStack {
                Button {
                    titleFocused = false
                    notesFocused = false
                    onSkip()
                } label: {
                    Text("Skip for now")
                        .font(FermentTheme.Typography.bodyFallback(13))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                        .underline()
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    titleFocused = false
                    notesFocused = false
                    let impact = UINotificationFeedbackGenerator()
                    impact.notificationOccurred(.warning)
                    onRemove()
                } label: {
                    Label(
                        goalPhase == .committed ? "Remove (-\(PointsConfig.stepDeletionPenalty) pts)" : "Remove step",
                        systemImage: "trash"
                    )
                    .font(FermentTheme.Typography.bodyFallback(13))
                    .foregroundColor(Color.red.opacity(0.55))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 32)
            .opacity(appeared ? 1 : 0)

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

#Preview {
    ZStack {
        LinearGradient(
            colors: [FermentTheme.Colors.completed.opacity(0.3), FermentTheme.Colors.background],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        VStack {
            Spacer()
            MicroStepView(
                step: MicroStep(text: "Grab a trash bag", state: .active, notes: ""),
                stepIndex: 0,
                totalSteps: 3,
                onDone: {},
                onSkip: {}
            )
        }
    }
}
