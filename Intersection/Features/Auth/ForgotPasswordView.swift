import SwiftUI

struct ForgotPasswordView: View {
    @State private var email = ""
    @State private var submitted = false

    var body: some View {
        VStack(spacing: DS.Spacing.l) {
            Text("Reset password")
                .font(.dsHeadline())
                .frame(maxWidth: .infinity, alignment: .leading)

            if submitted {
                Card {
                    Text("If an account exists for \(email), you’ll receive a reset link.")
                        .font(.dsBody())
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            } else {
                InputField(title: "Email", placeholder: "you@email.com", text: $email)
                PrimaryButton(title: "Send Reset Link") {
                    submitted = true
                }
            }

            Spacer()
        }
        .padding(DS.Spacing.l)
        .background(DS.Colors.background.ignoresSafeArea())
        .navigationTitle("Forgot Password")
        .navigationBarTitleDisplayMode(.inline)
    }
}
#Preview("ForgotPasswordView") {
    NavigationStack { ForgotPasswordView() }
}

