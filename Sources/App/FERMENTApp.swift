import SwiftUI

@main
struct FERMENTApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(\.themeOverride, appState.activeThemeOverride)
        }
    }
}
