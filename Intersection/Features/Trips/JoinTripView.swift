import SwiftUI

struct JoinTripView: View {
    @Environment(\.dismiss) private var dismiss
    let appState: AppState
    var onJoined: (() -> Void)? = nil

    @State private var showScanner = false
    @State private var linkText = ""
    @State private var errorMessage: String? = nil

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: DS.Spacing.l) {
                Text("Join a trip")
                    .font(.dsHeadline())

                Card {
                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("Scan QR")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        PrimaryButton(title: "Scan QR", icon: "qrcode.viewfinder") {
                            showScanner = true
                        }
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("Paste invite link or code")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        InputField(title: "Invite", placeholder: "Code or link", text: $linkText)
                        PrimaryButton(title: "Join Trip") {
                            Task { await joinFromText(linkText) }
                        }
                    }
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.dsCaption())
                        .foregroundStyle(.red)
                }

                Spacer()
            }
            .padding(DS.Spacing.l)
            .background(DS.Colors.background)
            .navigationTitle("Join")
            .toolbar {
                Button("Close") { dismiss() }
            }
            .sheet(isPresented: $showScanner) {
                QRCodeScannerView { code in
                    Task { await joinFromText(code) }
                }
            }
        }
    }

    @MainActor
    private func joinFromText(_ text: String) async {
        if let url = URL(string: text), let code = InviteLinkService.extractInviteCode(from: url) {
            if let tripId = await InviteLinkService.resolveInvite(code: code) {
                await TripJoinService.joinTrip(tripId: tripId, appState: appState)
                onJoined?()
                dismiss()
                return
            }
        }
        let code = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if !code.isEmpty, let tripId = await InviteLinkService.resolveInvite(code: code) {
            await TripJoinService.joinTrip(tripId: tripId, appState: appState)
            onJoined?()
            dismiss()
            return
        }
        errorMessage = "Invalid invite code."
    }
}
