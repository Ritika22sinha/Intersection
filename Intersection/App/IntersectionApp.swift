import SwiftUI
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    return true
  }
}

@main
struct IntersectioAPP: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView(appState: $appState)
        }
    }
}

struct RootView: View {
    @Binding var appState: AppState

    var body: some View {
        Group {
            if appState.isAuthenticated {
                MainTabView(appState: $appState)
            } else {
                AuthFlowView(appState: $appState)
            }
        }
        .tint(DS.Colors.primary)
        .preferredColorScheme(appState.prefersDarkMode ? .dark : nil)
        .onOpenURL { url in
            InviteLinkService.handle(url: url, appState: appState)
        }
        .task {
            appState.startAuthListener()
        }
    }
}
