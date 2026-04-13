import SwiftUI

/// A brew map task node. Pulses when active, dents when tapped.
struct TaskNode: View {
    let step: MicroStep
    var index: Int = 0
    var interactionDisabled: Bool = false
    var onTap: () -> Void

    @Environment(\.isOverdue) private var isOverdue
    @Environment(\.resolvedAccent) private var accent
    @State private var isPressed = false
    @State private var isPulsing = false

    private var nodeColor: Color {
        switch step.state {
        case .pending:   return Color(hex: "#EBEBEB")
        case .active:    return isOverdue ? FermentTheme.Colors.urgency : accent
        case .completed: return FermentTheme.Colors.completed
        }
    }

    private var iconColor: Color {
        switch step.state {
        case .pending:   return Color(hex: "#888888")
        case .active:    return FermentTheme.Colors.secondary
        case .completed: return .white
        }
    }

    var body: some View {
        Group {
            if interactionDisabled {
                nodeContent
                    .onTapGesture { onTap() }
            } else {
                Button {
                    withAnimation(FermentTheme.Animation.snapSpring) { isPressed = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(FermentTheme.Animation.snapSpring) { isPressed = false }
                    }
                    onTap()
                } label: {
                    nodeContent
                }
                .buttonStyle(.plain)
            }
        }
        .onAppear {
            if step.state == .active { isPulsing = true }
        }
        .onChange(of: step.state) { _, new in
            isPulsing = (new == .active)
        }
    }

    private var nodeContent: some View {
        ZStack {
            Circle()
                .fill((isOverdue ? FermentTheme.Colors.urgency : accent).opacity(0.28))
                .frame(
                    width: FermentTheme.Shape.nodeSize + 24,
                    height: FermentTheme.Shape.nodeSize + 24
                )
                .scaleEffect(isPulsing ? 1.0 : 0.5)
                .opacity(step.state == .active ? (isPulsing ? 1 : 0) : 0)
                .animation(
                    .easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                    value: isPulsing
                )

            Circle()
                .fill(nodeColor)
                .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                .frame(width: FermentTheme.Shape.nodeSize, height: FermentTheme.Shape.nodeSize)
                .shadow(
                    color: FermentTheme.Shadow.outerColor,
                    radius: isPressed ? 4  : 18,
                    x:     isPressed ? 2  : 8,
                    y:     isPressed ? 2  : 8
                )
                .shadow(
                    color: FermentTheme.Shadow.outerHighlightColor,
                    radius: isPressed ? 4  : 18,
                    x:     isPressed ? -2 : -8,
                    y:     isPressed ? -2 : -8
                )
                .scaleEffect(isPressed ? 0.92 : 1.0)
                .overlay(nodeIconView)
        }
    }

    @ViewBuilder
    private var nodeIconView: some View {
        if step.state == .completed {
            Image(systemName: "checkmark")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(iconColor)
        } else if let customIcon = step.icon {
            Image(systemName: customIcon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(iconColor)
        } else {
            // Default: step number
            Text("\(index + 1)")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(iconColor)
        }
    }
}

#Preview {
    HStack(spacing: 32) {
        TaskNode(step: MicroStep(text: "Pending step",   state: .pending),   onTap: {})
        TaskNode(step: MicroStep(text: "Active step",    state: .active),    onTap: {})
        TaskNode(step: MicroStep(text: "Done step",      state: .completed), onTap: {})
    }
    .padding(40)
    .background(Color(hex: "#FAF7F2"))
}
