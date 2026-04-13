import SwiftUI

/// The primary voice input button in The Cauldron.
/// Press-and-hold to record. Inflates on press, springs back on release.
struct MicButton: View {
    @Binding var isRecording: Bool
    var onStart: () -> Void
    var onStop: () -> Void

    @Environment(\.resolvedAccent) private var accent
    @State private var scale: CGFloat = 1.0
    @State private var outerRingScale: CGFloat = 1.0
    @State private var isAnimatingRings = false

    var body: some View {
        ZStack {
            // Animated rings when recording
            if isRecording {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(accent.opacity(0.15 - Double(i) * 0.04), lineWidth: 2)
                        .frame(
                            width: FermentTheme.Shape.micButtonSize + CGFloat(i + 1) * 30,
                            height: FermentTheme.Shape.micButtonSize + CGFloat(i + 1) * 30
                        )
                        .scaleEffect(isAnimatingRings ? 1.05 : 0.95)
                        .animation(
                            .easeInOut(duration: 0.8 + Double(i) * 0.2)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.15),
                            value: isAnimatingRings
                        )
                }
            }

            Circle()
                .fill(accent)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .frame(width: FermentTheme.Shape.micButtonSize, height: FermentTheme.Shape.micButtonSize)
                .shadow(
                    color: FermentTheme.Shadow.outerColor,
                    radius: isRecording ? 6 : 14,
                    x: isRecording ? 3 : FermentTheme.Shadow.outerX,
                    y: isRecording ? 3 : FermentTheme.Shadow.outerY
                )
                .shadow(
                    color: FermentTheme.Shadow.outerHighlightColor,
                    radius: isRecording ? 6 : 14,
                    x: isRecording ? -3 : -FermentTheme.Shadow.outerX,
                    y: isRecording ? -3 : -FermentTheme.Shadow.outerY
                )
                .overlay(
                    Image(systemName: isRecording ? "waveform" : "mic.fill")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundColor(FermentTheme.Colors.secondary)
                        .symbolEffect(.variableColor.iterative, isActive: isRecording)
                )
                .scaleEffect(scale)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isRecording {
                        withAnimation(FermentTheme.Animation.inflateSpring) {
                            scale = 1.08
                            isRecording = true
                        }
                        isAnimatingRings = true
                        onStart()
                    }
                }
                .onEnded { _ in
                    withAnimation(FermentTheme.Animation.snapSpring) {
                        scale = 1.0
                        isRecording = false
                    }
                    isAnimatingRings = false
                    onStop()
                }
        )
    }
}

#Preview {
    @Previewable @State var recording = false
    VStack(spacing: 24) {
        MicButton(isRecording: $recording, onStart: {}, onStop: {})
        Text(recording ? "Recording…" : "Hold to start brain-dumping")
            .font(FermentTheme.Typography.bodyFallback(15))
            .foregroundColor(FermentTheme.Colors.secondary)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(hex: "#FAF7F2"))
}
