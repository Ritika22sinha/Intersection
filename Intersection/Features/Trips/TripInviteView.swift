import SwiftUI
import FirebaseAuth

struct TripInviteView: View {
    @Environment(\.dismiss) private var dismiss
    let trip: Trip

    @State private var inviteCode: String? = nil

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: DS.Spacing.l) {
                Text("Invite to \(trip.name)")
                    .font(.dsHeadline())

                Card {
                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("Invite code")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        if let inviteCode {
                            Text(inviteCode)
                                .font(.dsTitle())
                                .foregroundStyle(DS.Colors.textPrimary)
                        } else {
                            ProgressView()
                        }
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("QR code")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        if let inviteCode {
                            let url = InviteLinkService.inviteURL(code: inviteCode)
                            QRCodeView(text: url.absoluteString)
                                .frame(width: 220, height: 220)
                                .padding(12)
                                .background(DS.Colors.card)
                                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.m))
                                .overlay(
                                    RoundedRectangle(cornerRadius: DS.Radius.m)
                                        .stroke(DS.Colors.border, lineWidth: 1)
                                )
                                .frame(maxWidth: .infinity, alignment: .center)
                        } else {
                            ProgressView()
                                .frame(height: 200)
                        }
                    }
                }

                if let inviteCode {
                    let url = InviteLinkService.inviteURL(code: inviteCode)
                    Card {
                        VStack(alignment: .leading, spacing: DS.Spacing.s) {
                            Text("Share link")
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                            Text(url.absoluteString)
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                                .lineLimit(2)
                            ShareLink(item: url) {
                                Label("Share Invite", systemImage: "square.and.arrow.up")
                                    .font(.dsBody().weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(DS.Colors.primary)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.m))
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding(DS.Spacing.l)
            .background(DS.Colors.background)
            .navigationTitle("Invite")
            .toolbar {
                Button("Close") { dismiss() }
            }
            .task {
                if let userId = FirebaseService.auth.currentUser?.uid {
                    inviteCode = await InviteLinkService.createInviteCode(tripId: trip.id, createdBy: userId)
                }
            }
        }
    }
}
