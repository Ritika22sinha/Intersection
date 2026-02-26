import SwiftUI

struct AuthFlowView: View {
    @Binding var appState: AppState
    @State private var path: [AuthRoute] = []
    @State private var viewModel = AuthViewModel(repository: FirebaseAuthRepository())

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeView(
                onSignIn: { path.append(.signIn) },
                onSignUp: { path.append(.signUp) }
            )
            .navigationDestination(for: AuthRoute.self) { route in
                switch route {
                case .signIn:
                    SignInView(
                        viewModel: viewModel,
                        onForgot: { path.append(.forgot) },
                        onSignedIn: { user in
                            FirebaseService.log("login_success")
                            appState.signIn(user: user)
                        }
                    )
                case .signUp:
                    SignUpView(
                        viewModel: viewModel,
                        onSignedUp: { user in
                            FirebaseService.log("signup_success")
                            appState.signIn(user: user)
                        }
                    )
                case .forgot:
                    ForgotPasswordView()
                }
            }
        }
        .background(DS.Colors.background)
    }
}

enum AuthRoute: Hashable {
    case signIn
    case signUp
    case forgot
}
