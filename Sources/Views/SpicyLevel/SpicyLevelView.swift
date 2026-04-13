import SwiftUI

/// Pace Level — the difficulty calibration screen.
/// User drags a slider from "Baby Steps" (1) to "Full Sprint" (5).
/// Controls AI decomposition granularity (lower = more micro-steps).
struct PaceLevelView: View {
    var goalText: String
    var onConfirmed: (Int, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.resolvedBackground) private var resolvedBackground
    @Environment(\.resolvedAccent) private var accent
    @State private var level: Double = 3
    @State private var appeared = false
    @State private var iconScale: CGFloat = 0.8
    @State private var roadmapName: String

    init(goalText: String, onConfirmed: @escaping (Int, String) -> Void) {
        self.goalText = goalText
        self.onConfirmed = onConfirmed
        _roadmapName = State(initialValue: "")
    }

    private var intLevel: Int { Int(level.rounded()) }

    private var levelLabel: String {
        switch intLevel {
        case 1: return "Baby Steps"
        case 2: return "Easy"
        case 3: return "Steady"
        case 4: return "Brisk"
        case 5: return "Full Sprint"
        default: return "Steady"
        }
    }

    private var paceIcon: String {
        switch intLevel {
        case 1: return "tortoise.fill"
        case 2: return "figure.walk"
        case 3: return "figure.run"
        case 4: return "hare.fill"
        case 5: return "flame.fill"
        default: return "figure.run"
        }
    }

    private var faceColor: Color {
        switch intLevel {
        case 1: return Color(hex: "#5BBFAD")  // vivid teal — calm, cool
        case 2: return Color(hex: "#72C462")  // vivid leaf green — easy, natural
        case 3: return Color(hex: "#F5C843")  // vivid golden yellow — warm, steady
        case 4: return Color(hex: "#F5A623")  // vivid orange — brisk, energised
        case 5: return Color(hex: "#E85D5D")  // vivid red — full intensity
        default: return Color(hex: "#F5C843")
        }
    }

    var body: some View {
        ZStack {
            resolvedBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Back button
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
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

                // Header
                VStack(spacing: 8) {
                    Text("Set your Pace")
                        .font(FermentTheme.Typography.headingFallback(30))
                        .foregroundColor(FermentTheme.Colors.secondary)

                    Text("Choose how big each step should be.")
                        .font(FermentTheme.Typography.bodyFallback(15))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

                Spacer().frame(height: 40)

                // Icon indicator
                ZStack {
                    Circle()
                        .fill(faceColor.opacity(0.15))
                        .frame(width: 140, height: 140)

                    Circle()
                        .fill(faceColor.opacity(0.25))
                        .overlay(Circle().stroke(Color.white, lineWidth: 3))
                        .frame(width: 110, height: 110)
                        .shadow(color: faceColor.opacity(0.3), radius: 12, x: 4, y: 4)
                        .shadow(color: .white.opacity(0.8), radius: 12, x: -4, y: -4)

                    Image(systemName: paceIcon)
                        .font(.system(size: 48, weight: .semibold))
                        .foregroundColor(faceColor)
                        .symbolRenderingMode(.hierarchical)
                }
                .scaleEffect(iconScale)
                .animation(FermentTheme.Animation.snapSpring, value: intLevel)
                .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 16)

                Text(levelLabel)
                    .font(FermentTheme.Typography.headingFallback(20))
                    .foregroundColor(faceColor)
                    .animation(FermentTheme.Animation.snapSpring, value: intLevel)

                Spacer().frame(height: 40)

                // Slider
                VStack(spacing: 12) {
                    PaceSlider(value: $level, range: 1...5) {
                        withAnimation(FermentTheme.Animation.snapSpring) {
                            iconScale = 1.12
                        }
                        withAnimation(FermentTheme.Animation.snapSpring.delay(0.1)) {
                            iconScale = 1.0
                        }
                    }
                    .padding(.horizontal, 32)

                    HStack {
                        Text("Baby Steps")
                        Spacer()
                        Text("Full Sprint")
                    }
                    .font(FermentTheme.Typography.microCopyFallback(11))
                    .foregroundColor(FermentTheme.Colors.secondary.opacity(0.45))
                    .padding(.horizontal, 36)

                    Text("Lower pace = more granular steps. Higher pace = fewer, bigger milestones.")
                        .font(FermentTheme.Typography.microCopyFallback(11))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.35))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                        .padding(.top, 4)
                }
                .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 48)

                // Goal preview
                ClaymorphicCard(padding: 16) {
                    HStack(spacing: 12) {
                        Image(systemName: "quote.bubble.fill")
                            .font(.system(size: 16))
                            .foregroundColor(accent)
                        Text(goalText)
                            .font(FermentTheme.Typography.bodyFallback(15))
                            .foregroundColor(FermentTheme.Colors.secondary)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 20)

                // Roadmap name field
                VStack(alignment: .leading, spacing: 6) {
                    Text("ROADMAP NAME")
                        .font(FermentTheme.Typography.microCopyFallback(10))
                        .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                        .kerning(1.5)

                    TextField("Name your Roadmap", text: $roadmapName)
                        .font(FermentTheme.Typography.bodyFallback(15))
                        .foregroundColor(FermentTheme.Colors.secondary)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color.white)
                                .shadow(color: FermentTheme.Shadow.outerColor, radius: 4, x: 2, y: 2)
                                .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 4, x: -2, y: -2)
                        )
                }
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 24)

                // CTA
                ClaymorphicButton(label: "Draw My Map") {
                    let name = roadmapName.trimmingCharacters(in: .whitespaces)
                    onConfirmed(intLevel, name.isEmpty ? String(goalText.prefix(40)) : name)
                }
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0)

                Spacer()
            }
        }
        .onAppear {
            withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                appeared = true
                iconScale = 1.0
            }
        }
    }
}

// MARK: - Custom Pace Slider

private struct PaceSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var onChanged: () -> Void

    private let stops = 5
    private let paceColors: [Color] = (1...5).map { FermentTheme.Colors.pace($0) }

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width
            let thumbX = CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)) * trackWidth

            ZStack(alignment: .leading) {
                // Track — full gradient always visible, dimmed
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(colors: paceColors.map { $0.opacity(0.2) },
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white, lineWidth: 1))
                    .shadow(color: FermentTheme.Shadow.outerColor.opacity(0.5), radius: 4, x: 2, y: 2)
                    .frame(height: 10)

                // Filled portion — same gradient clipped to thumb position
                LinearGradient(colors: paceColors, startPoint: .leading, endPoint: .trailing)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .frame(width: max(10, thumbX), height: 10)
                    .animation(FermentTheme.Animation.snapSpring, value: value)

                // Stop dots
                HStack(spacing: 0) {
                    ForEach(0..<stops, id: \.self) { i in
                        Circle()
                            .fill(Double(i + 1) <= value ? Color.white.opacity(0.7) : Color.white.opacity(0.3))
                            .frame(width: 6, height: 6)
                        if i < stops - 1 { Spacer() }
                    }
                }
                .padding(.horizontal, 6)

                // Thumb — matches current pace color
                Circle()
                    .fill(paceColors[max(0, min(4, Int(value.rounded()) - 1))])
                    .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                    .frame(width: 30, height: 30)
                    .shadow(color: FermentTheme.Shadow.outerColor, radius: 8, x: 3, y: 3)
                    .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 8, x: -3, y: -3)
                    .offset(x: thumbX - 15)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { drag in
                                let newValue = Double(drag.location.x / trackWidth) * (range.upperBound - range.lowerBound) + range.lowerBound
                                let clamped = min(max(newValue, range.lowerBound), range.upperBound)
                                let snapped = Double(Int(clamped.rounded()))
                                if snapped != Double(Int(value.rounded())) {
                                    withAnimation(FermentTheme.Animation.snapSpring) { value = snapped }
                                    onChanged()
                                    let impact = UIImpactFeedbackGenerator(style: .light)
                                    impact.impactOccurred()
                                }
                            }
                    )
            }
            .frame(height: 30)
        }
        .frame(height: 30)
    }
}

#Preview {
    PaceLevelView(goalText: "Clean my apartment") { _, _ in }
}
