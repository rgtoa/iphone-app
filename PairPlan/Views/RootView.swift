import SwiftUI
import SwiftData

struct RootView: View {
    @Query private var pairs: [Pair]

    var body: some View {
        if let pair = pairs.first {
            MainTabView(pair: pair)
        } else {
            OnboardingView()
        }
    }
}

private struct MainTabView: View {
    let pair: Pair

    var body: some View {
        TabView {
            NavigationStack { DayView(pair: pair) }
                .tabItem { Label("Today", systemImage: "calendar.day.timeline.left") }

            NavigationStack { WeekView(pair: pair) }
                .tabItem { Label("Week", systemImage: "calendar") }

            NavigationStack { SettingsView(pair: pair) }
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
