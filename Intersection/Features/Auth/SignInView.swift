import SwiftUI

struct SignInView: View {
    @State var viewModel: AuthViewModel
    let onForgot: () -> Void
    let onSignedIn: (User) -> Void

    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: DS.Spacing.l) {
            Text("Welcome back")
                .font(.dsHeadline())
                .frame(maxWidth: .infinity, alignment: .leading)

            InputField(title: "Email", placeholder: "you@email.com", text: $email)
            InputField(title: "Password", placeholder: "••••••••", text: $password, isSecure: true)

            Button("Forgot Password?", action: onForgot)
                .font(.dsCaption())
                .foregroundStyle(DS.Colors.primary)
                .frame(maxWidth: .infinity, alignment: .trailing)

            PrimaryButton(title: viewModel.isLoading ? "Signing In..." : "Sign In") {
                Task {
                    if let user = await viewModel.login(email: email, password: password) {
                        onSignedIn(user)
                    }
                }
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.dsCaption())
                    .foregroundStyle(.red)
            }

            Spacer()
        }
        .padding(DS.Spacing.l)
        .background(DS.Colors.background.ignoresSafeArea())
        .navigationTitle("Sign In")
        .navigationBarTitleDisplayMode(.inline)
    }
}
#Preview("SignInView") {
    // Provide simple mock dependencies for preview
    let mockViewModel = AuthViewModel(repository: MockAuthRepository())
    NavigationStack {
        SignInView(
            viewModel: mockViewModel,
            onForgot: {},
            onSignedIn: { _ in }
        )
    }
}

