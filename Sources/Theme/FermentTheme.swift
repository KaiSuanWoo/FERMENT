import SwiftUI

enum FermentTheme {

    // MARK: - Colors

    enum Colors {
        /// Salmon pink — CTAs, active nodes, mic button, FAB
        static let primary = Color(hex: "#F8C5C1")
        /// Warm brown — accents, text emphasis
        static let secondary = Color(hex: "#B66D65")
        /// Teal — links, highlights
        static let tertiary = Color(hex: "#00A58D")
        /// Warm cream — app background
        static let background = Color(hex: "#FAF7F2")
        /// Vivid green — completed tasks, Done button
        static let completed = Color(hex: "#72C462")

        /// Returns the vivid color for a given pace level (1–5)
        static func pace(_ level: Int) -> Color {
            switch level {
            case 1: return Color(hex: "#5BBFAD")
            case 2: return Color(hex: "#72C462")
            case 3: return Color(hex: "#F5C843")
            case 4: return Color(hex: "#F5A623")
            case 5: return Color(hex: "#E85D5D")
            default: return Color(hex: "#F5C843")
            }
        }
        /// Buttercream — brew map path connectors
        static let connector = Color(hex: "#F5E6C8")
        /// Pure white — surface borders, card backgrounds
        static let surface = Color.white

        // Urgency (overdue goals)
        /// Warm red — overdue accents, timer text
        static let urgency = Color(hex: "#E85D5D")
        /// Subtle red tint — background when overdue
        static let urgencyBackground = Color(hex: "#FFF0F0")
        /// Pinkish-red — connector paths when overdue
        static let urgencyConnector = Color(hex: "#F5C5C5")
    }

    // MARK: - Typography

    enum Typography {
        static func heading(_ size: CGFloat = 24) -> Font {
            .custom("Quicksand-Bold", size: size)
        }
        static func body(_ size: CGFloat = 16) -> Font {
            .custom("Nunito-SemiBold", size: size)
        }
        static func microCopy(_ size: CGFloat = 12) -> Font {
            .custom("Nunito-ExtraBold", size: size)
        }

        /// Fallback to system fonts when custom fonts aren't bundled yet
        static func headingFallback(_ size: CGFloat = 24) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }
        static func bodyFallback(_ size: CGFloat = 16) -> Font {
            .system(size: size, weight: .semibold, design: .rounded)
        }
        static func microCopyFallback(_ size: CGFloat = 12) -> Font {
            .system(size: size, weight: .heavy, design: .rounded)
        }
    }

    // MARK: - Shape

    enum Shape {
        static let cardRadius: CGFloat = 32
        static let pillRadius: CGFloat = 999
        static let nodeSize: CGFloat = 64
        static let micButtonSize: CGFloat = 120
        static let fabSize: CGFloat = 56
    }

    // MARK: - Shadows

    enum Shadow {
        /// Standard outer claymorphic shadow
        static func outer() -> some View {
            EmptyView()
        }
        static let outerX: CGFloat = 6
        static let outerY: CGFloat = 6
        static let outerBlur: CGFloat = 14
        static let outerColor = Color(red: 210/255, green: 195/255, blue: 195/255, opacity: 0.4)
        static let outerHighlightColor = Color.white.opacity(0.9)
    }

    // MARK: - Animation

    enum Animation {
        /// Standard bouncy spring for entrances and taps
        static let spring = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.6)
        /// Snappier spring for quick feedback
        static let snapSpring = SwiftUI.Animation.spring(response: 0.25, dampingFraction: 0.65)
        /// Slower, heavier spring for large elements inflating in
        static let inflateSpring = SwiftUI.Animation.spring(response: 0.55, dampingFraction: 0.55)
    }
}

// MARK: - View Modifiers

struct ClaymorphicSurface: ViewModifier {
    var isPressed: Bool = false
    var radius: CGFloat = FermentTheme.Shape.cardRadius

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .shadow(
                        color: FermentTheme.Shadow.outerColor,
                        radius: FermentTheme.Shadow.outerBlur,
                        x: isPressed ? 0 : FermentTheme.Shadow.outerX,
                        y: isPressed ? 0 : FermentTheme.Shadow.outerY
                    )
                    .shadow(
                        color: FermentTheme.Shadow.outerHighlightColor,
                        radius: FermentTheme.Shadow.outerBlur,
                        x: isPressed ? 0 : -FermentTheme.Shadow.outerX,
                        y: isPressed ? 0 : -FermentTheme.Shadow.outerY
                    )
            )
    }
}

extension View {
    func claymorphic(isPressed: Bool = false, radius: CGFloat = FermentTheme.Shape.cardRadius) -> some View {
        modifier(ClaymorphicSurface(isPressed: isPressed, radius: radius))
    }
}

// MARK: - Overdue Environment Key

private struct OverdueEnvironmentKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var isOverdue: Bool {
        get { self[OverdueEnvironmentKey.self] }
        set { self[OverdueEnvironmentKey.self] = newValue }
    }
}

// MARK: - Color Hex Init

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255
        )
    }
}
