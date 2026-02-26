import SwiftUI

struct MainTabView: View {
    @Binding var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            TripsRootView(appState: appState)
                .tabItem { Label("Trips", systemImage: "airplane") }
                .tag(MainTab.trips)

            ExpensesRootView()
                .tabItem { Label("Expenses", systemImage: "list.bullet.rectangle") }
                .tag(MainTab.expenses)

            InsightsRootView()
                .tabItem { Label("Insights", systemImage: "chart.bar.xaxis") }
                .tag(MainTab.insights)

            SettingsRootView(appState: appState)
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(MainTab.settings)
        }
    }
}
