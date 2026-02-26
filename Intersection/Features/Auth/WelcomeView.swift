import SwiftUI

struct WelcomeView: View {
    let onSignIn: () -> Void
    let onSignUp: () -> Void

    var body: some View {
        VStack(spacing: DS.Spacing.l) {
            Spacer()
            VStack(spacing: DS.Spacing.s) {
                Image(systemName: "airplane.departure")
                    .font(.system(size: 42))
                    .foregroundStyle(DS.Colors.primary)
                Text("SAVE₹")
                    .font(.dsTitle())
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("Track trips, split costs, stay in sync.")
                    .font(.dsBody())
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            Spacer()
            VStack(spacing: DS.Spacing.m) {
                PrimaryButton(title: "Sign In", action: onSignIn)
                SecondaryButton(title: "Create Account", action: onSignUp)
            }
            .padding(.horizontal, DS.Spacing.l)
            .padding(.bottom, DS.Spacing.xl)
        }
        .padding(.top, DS.Spacing.xl)
        .background(DS.Colors.background.ignoresSafeArea())
    }
}
#Preview {
    WelcomeView(onSignIn: {}, onSignUp: {})
}

