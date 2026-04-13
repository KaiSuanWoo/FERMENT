import SwiftUI

/// A pillowy clay-morphic card container
struct ClaymorphicCard<Content: View>: View {
    var padding: CGFloat = 20
    var radius: CGFloat = FermentTheme.Shape.cardRadius
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .claymorphic(radius: radius)
    }
}

/// A pressable claymorphic button with spring physical feedback and idle breathing pulse.
struct ClaymorphicButton: View {
    let label: String
    var color: Color = FermentTheme.Colors.secondary
    var textColor: Color = Color.white
    var font: Font = FermentTheme.Typography.bodyFallback(17)
    var action: () -> Void

    @State private var isPressed = false
    @State private var pulse = false

    var body: some View {
        Button {
            action()
        } label: {
            Text(label)
                .font(font)
                .foregroundColor(textColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .padding(.horizontal, 24)
                .background(
                    Capsule()
                        .fill(color)
                        .overlay(Capsule().stroke(Color.white, lineWidth: 2))
                        .shadow(
                            color: FermentTheme.Shadow.outerColor,
                            radius: isPressed ? 4 : 10,
                            x: isPressed ? 2 : FermentTheme.Shadow.outerX,
                            y: isPressed ? 2 : FermentTheme.Shadow.outerY
                        )
                        .shadow(
                            color: FermentTheme.Shadow.outerHighlightColor,
                            radius: isPressed ? 4 : 10,
                            x: isPressed ? -2 : -FermentTheme.Shadow.outerX,
                            y: isPressed ? -2 : -FermentTheme.Shadow.outerY
                        )
                )
                .scaleEffect(isPressed ? 0.96 : (pulse ? 1.03 : 1.0))
        }
        .buttonStyle(.plain)
        ._onButtonGesture(pressing: { pressing in
            withAnimation(FermentTheme.Animation.snapSpring) {
                isPressed = pressing
                if pressing { pulse = false }
            }
        }, perform: {})
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.4)
                .repeatForever(autoreverses: true)
                .delay(0.6)
            ) {
                pulse = true
            }
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ClaymorphicCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Clean my apartment")
                    .font(FermentTheme.Typography.headingFallback(18))
                Text("6 micro-steps")
                    .font(FermentTheme.Typography.bodyFallback(14))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }

        ClaymorphicButton(label: "Draw My Map") {}
        ClaymorphicButton(label: "Done!", color: FermentTheme.Colors.completed, textColor: .white) {}
    }
    .padding(24)
    .background(FermentTheme.Colors.background)
}
