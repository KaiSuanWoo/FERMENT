import SwiftUI

// MARK: - Theme Override

/// Holds optional color overrides for the 3 dynamic tokens.
/// nil values fall back to the static defaults in FermentTheme.Colors.
struct ThemeOverride: Equatable {
    var accent: Color?
    var background: Color?
    var connector: Color?
}

// MARK: - Environment Key

private struct ThemeOverrideKey: EnvironmentKey {
    static let defaultValue = ThemeOverride()
}

extension EnvironmentValues {
    var themeOverride: ThemeOverride {
        get { self[ThemeOverrideKey.self] }
        set { self[ThemeOverrideKey.self] = newValue }
    }
}

// MARK: - Resolved Color Helpers

/// View extension to read resolved theme colors from the environment.
/// Usage: `@Environment(\.resolvedAccent) private var accent`
private struct ResolvedAccentKey: EnvironmentKey {
    static let defaultValue: Color = FermentTheme.Colors.primary
}

private struct ResolvedBackgroundKey: EnvironmentKey {
    static let defaultValue: Color = FermentTheme.Colors.background
}

private struct ResolvedConnectorKey: EnvironmentKey {
    static let defaultValue: Color = FermentTheme.Colors.connector
}

extension EnvironmentValues {
    var resolvedAccent: Color {
        get { themeOverride.accent ?? FermentTheme.Colors.primary }
    }
    var resolvedBackground: Color {
        get { themeOverride.background ?? FermentTheme.Colors.background }
    }
    var resolvedConnector: Color {
        get { themeOverride.connector ?? FermentTheme.Colors.connector }
    }
}
