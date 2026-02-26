import SwiftUI

struct SignUpView: View {
    @State var viewModel: AuthViewModel
    let onSignedUp: (User) -> Void

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirm = ""

    var body: some View {
        VStack(spacing: DS.Spacing.l) {
            Text("Create account")
                .font(.dsHeadline())
                .frame(maxWidth: .infinity, alignment: .leading)

            InputField(title: "Name", placeholder: "Your name", text: $name)
            InputField(title: "Email", placeholder: "you@email.com", text: $email)
            InputField(title: "Password", placeholder: "••••••••", text: $password, isSecure: true)
            InputField(title: "Confirm", placeholder: "••••••••", text: $confirm, isSecure: true)

            PrimaryButton(title: viewModel.isLoading ? "Creating..." : "Create Account") {
                Task {
                    guard !name.isEmpty, !email.isEmpty, password == confirm else {
                        viewModel.errorMessage = "Please check your details."
                        return
                    }
                    if let user = await viewModel.signup(name: name, email: email, password: password) {
                        onSignedUp(user)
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
        .navigationTitle("Sign Up")
        .navigationBarTitleDisplayMode(.inline)
    }
}
