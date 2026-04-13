import SwiftUI

/// The Navigator — voice input screen.
/// User holds the mic button to speak their goal.
/// Transcribed text is editable before moving to Pace Level calibration.
struct NavigatorView: View {
    var onGoalConfirmed: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.resolvedBackground) private var resolvedBackground
    @Environment(\.resolvedConnector) private var resolvedConnector

    @State private var isRecording = false
    @State private var transcribedText = ""
    @State private var showPaceLevel = false
    @State private var appeared = false
    @State private var isEditingTranscription = false
    @FocusState private var transcriptionFocused: Bool

    private let demoTexts = [
        "I need to clean my apartment",
        "Work on my portfolio",
        "Go for a 20-minute walk",
        "Organize my desk",
    ]

    var body: some View {
        ZStack {
            resolvedBackground.ignoresSafeArea()
            DecorativeCircles()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(FermentTheme.Colors.secondary)
                            .frame(width: 40, height: 40)
                            .background(
                                Circle()
                                    .fill(Color.white)
                                    .shadow(color: FermentTheme.Shadow.outerColor, radius: 6, x: 2, y: 2)
                                    .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 6, x: -2, y: -2)
                            )
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                Spacer()

                // Header text
                VStack(spacing: 8) {
                    Text("The Navigator")
                        .font(FermentTheme.Typography.microCopyFallback(12))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))
                        .kerning(2)
                        .textCase(.uppercase)

                    Text("What's on your mind?")
                        .font(FermentTheme.Typography.headingFallback(28))
                        .foregroundColor(FermentTheme.Colors.secondary)
                        .multilineTextAlignment(.center)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

                Spacer().frame(height: 48)

                // Mic button
                MicButton(
                    isRecording: $isRecording,
                    onStart: { simulateTranscription() },
                    onStop: {}
                )
                .scaleEffect(appeared ? 1 : 0.5)
                .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 28)

                // Transcription area — editable after text arrives
                Group {
                    if transcribedText.isEmpty {
                        VStack(spacing: 10) {
                            Text("Hold to start brain-dumping")
                                .font(FermentTheme.Typography.bodyFallback(15))
                                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.5))

                            Text("Be specific — mention your timeline, obstacles, and what success looks like for a better roadmap.")
                                .font(FermentTheme.Typography.bodyFallback(13))
                                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.35))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 8)
                        }
                    } else {
                        ZStack(alignment: .topTrailing) {
                            TextEditor(text: $transcribedText)
                                .font(FermentTheme.Typography.bodyFallback(17))
                                .foregroundColor(FermentTheme.Colors.secondary)
                                .scrollContentBackground(.hidden)
                                .multilineTextAlignment(.center)
                                .focused($transcriptionFocused)
                                .frame(minHeight: 60, maxHeight: 120)
                                .padding(.horizontal, 32)
                                .padding(.top, 4)

                            // Pencil badge to signal editability
                            Image(systemName: transcriptionFocused ? "keyboard.chevron.compact.down" : "pencil")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                                .padding(8)
                                .onTapGesture {
                                    if transcriptionFocused {
                                        transcriptionFocused = false
                                    } else {
                                        transcriptionFocused = true
                                    }
                                }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(resolvedConnector.opacity(0.5))
                        )
                        .padding(.horizontal, 24)
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                    }
                }
                .animation(FermentTheme.Animation.spring, value: transcribedText)

                Spacer().frame(height: 36)

                if !transcribedText.isEmpty {
                    ClaymorphicButton(label: "Set your Pace →") {
                        transcriptionFocused = false
                        showPaceLevel = true
                    }
                    .padding(.horizontal, 32)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Spacer()
            }
        }
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                appeared = true
            }
        }
        .fullScreenCover(isPresented: $showPaceLevel) {
            PaceLevelView(goalText: transcribedText) { _, roadmapName in
                showPaceLevel = false
                onGoalConfirmed(roadmapName)
            }
        }
    }

    private func simulateTranscription() {
        let text = demoTexts.randomElement() ?? "I want to get things done"
        var chars = ""
        for (i, char) in text.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.04) {
                chars.append(char)
                withAnimation(FermentTheme.Animation.snapSpring) {
                    transcribedText = chars
                }
            }
        }
    }
}

// MARK: - Decorative background circles

private struct DecorativeCircles: View {
    @Environment(\.resolvedAccent) private var accent
    @Environment(\.resolvedConnector) private var resolvedConnector

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Circle()
                    .fill(accent.opacity(0.18))
                    .frame(width: 280, height: 280)
                    .offset(x: geo.size.width * 0.55, y: -60)

                Circle()
                    .fill(accent.opacity(0.1))
                    .frame(width: 180, height: 180)
                    .offset(x: -60, y: geo.size.height * 0.65)

                Circle()
                    .fill(resolvedConnector.opacity(0.6))
                    .frame(width: 120, height: 120)
                    .offset(x: geo.size.width * 0.7, y: geo.size.height * 0.7)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

#Preview {
    NavigatorView { _ in }
}
