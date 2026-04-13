import SwiftUI

/// Profile tab — shows total points, stats, and link to archived maps.
struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.resolvedAccent) private var accent
    @Environment(\.resolvedBackground) private var resolvedBackground
    @State private var appeared = false
    @State private var showShop = false

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer().frame(height: 8)

                    // Points card
                    VStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 32))
                            .foregroundColor(accent)

                        Text("\(appState.profile.totalPoints)")
                            .font(FermentTheme.Typography.headingFallback(40))
                            .foregroundColor(FermentTheme.Colors.secondary)

                        Text("TOTAL POINTS")
                            .font(FermentTheme.Typography.microCopyFallback(11))
                            .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                            .kerning(2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .claymorphic()
                    .overlay(alignment: .bottomTrailing) {
                        Button {
                            showShop = true
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(FermentTheme.Colors.secondary)
                                    .frame(width: 40, height: 40)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                    .shadow(color: FermentTheme.Shadow.outerColor, radius: 6, x: 2, y: 2)
                                    .shadow(color: FermentTheme.Shadow.outerHighlightColor, radius: 6, x: -2, y: -2)
                                Image(systemName: "storefront.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                        .buttonStyle(.plain)
                        .offset(x: -12, y: -12)
                    }
                    .padding(.horizontal, 24)
                    .opacity(appeared ? 1 : 0)
                    .scaleEffect(appeared ? 1 : 0.9)

                    // Stats row
                    HStack(spacing: 16) {
                        statCard(
                            icon: "flag.checkered",
                            value: "\(appState.completedGoals.count + appState.archivedGoals.count)",
                            label: "COMPLETED"
                        )
                        statCard(
                            icon: "map.fill",
                            value: "\(appState.activeGoals.count)",
                            label: "ACTIVE"
                        )
                    }
                    .padding(.horizontal, 24)
                    .opacity(appeared ? 1 : 0)

                    Spacer(minLength: 40)
                }
            }
            .background(resolvedBackground.ignoresSafeArea())
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.light, for: .navigationBar)
            .onAppear {
                withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
                    appeared = true
                }
            }
            .sheet(isPresented: $showShop) {
                PointShopView()
                    .environment(appState)
                    .presentationDetents([.large])
                    .presentationCornerRadius(FermentTheme.Shape.cardRadius)
                    .presentationBackground(.ultraThinMaterial)
            }
        }
    }

    private func statCard(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.6))
            Text(value)
                .font(FermentTheme.Typography.headingFallback(24))
                .foregroundColor(FermentTheme.Colors.secondary)
            Text(label)
                .font(FermentTheme.Typography.microCopyFallback(9))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.4))
                .kerning(1.5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .claymorphic()
    }
}
