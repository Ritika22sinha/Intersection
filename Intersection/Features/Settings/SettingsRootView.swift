import SwiftUI
import Observation
import FirebaseAuth

struct SettingsRootView: View {
    let appState: AppState

    var body: some View {
        NavigationStack {
            SettingsView(appState: appState)
                .navigationTitle("Settings")
        }
    }
}

struct SettingsView: View {
    @Bindable var appState: AppState
    @State private var notificationsEnabled = false
    @State private var showDeleteConfirm = false
    @State private var deleteError: String? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.l) {
                Card {
                    HStack(spacing: DS.Spacing.m) {
                        Circle()
                            .fill(DS.Colors.primary.opacity(0.2))
                            .frame(width: 56, height: 56)
                            .overlay(
                                Text(initials)
                                    .font(.dsHeadline())
                                    .foregroundStyle(DS.Colors.primary)
                            )
                        VStack(alignment: .leading, spacing: 4) {
                            Text(appState.currentUser?.name ?? "Traveler")
                                .font(.dsHeadline())
                            Text(appState.currentUser?.email ?? "you@email.com")
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                        Spacer()
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("Appearance")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        Toggle("Dark Mode", isOn: $appState.prefersDarkMode)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("App Settings")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        Toggle("Notifications", isOn: $notificationsEnabled)
                    }
                }

                if let deleteError {
                    Text(deleteError)
                        .font(.dsCaption())
                        .foregroundStyle(.red)
                }

                Card {
                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("Account")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        PrimaryButton(title: "Log Out") {
                            FirebaseService.log("logout")
                            appState.signOut()
                        }
                        SecondaryButton(title: "Delete Account") {
                            showDeleteConfirm = true
                        }
                    }
                }
            }
            .padding(DS.Spacing.l)
        }
        .background(DS.Colors.background)
        .confirmationDialog(
            "Delete your account?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Account", role: .destructive) {
                Task { await deleteAccount() }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will permanently delete your account. You may need to sign in again to reauthenticate.")
        }
    }

    private func deleteAccount() async {
        deleteError = nil
        guard let user = FirebaseService.auth.currentUser else {
            deleteError = "No user found."
            return
        }
        do {
            try await user.delete()
            FirebaseService.log("account_deleted")
            appState.signOut()
        } catch {
            deleteError = "Unable to delete account. Please sign in again and try." 
        }
    }

    private var initials: String {
        let name = appState.currentUser?.name ?? "Traveler"
        let parts = name.split(separator: " ")
        let first = parts.first?.first.map(String.init) ?? "T"
        let second = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (first + second).uppercased()
    }
}
