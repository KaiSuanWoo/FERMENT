import SwiftUI

/// Root navigation shell with tab bar: Map, Roadmaps, Profile.
struct RootView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedTab: Tab = .map

    enum Tab {
        case map, roadmaps, profile
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DungeonView()
                .tag(Tab.map)
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }

            RoadmapsView { goalId in
                appState.pendingGoalId = goalId
                withAnimation { selectedTab = .map }
            }
            .tag(Tab.roadmaps)
            .tabItem {
                Label("Roadmaps", systemImage: "list.bullet.rectangle.portrait.fill")
            }

            ProfileView()
                .tag(Tab.profile)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .tint(FermentTheme.Colors.secondary)
    }
}
