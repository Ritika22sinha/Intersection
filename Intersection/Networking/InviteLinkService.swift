import Foundation
import FirebaseFirestore

enum InviteLinkService {
    static let fallbackBaseURL = "https://saveapp.link"

    static func createInviteCode(tripId: String, createdBy: String) async -> String {
        let code = randomCode()
        let data: [String: Any] = [
            "tripId": tripId,
            "createdBy": createdBy,
            "createdAt": Timestamp(date: Date())
        ]
        try? await FirebaseService.db.collection("invites").document(code).setData(data)
        return code
    }

    static func resolveInvite(code: String) async -> String? {
        let doc = try? await FirebaseService.db.collection("invites").document(code).getDocument()
        let tripId = doc?.data()?["tripId"] as? String
        return tripId
    }

    static func inviteURL(code: String) -> URL {
        URL(string: "\(fallbackBaseURL)/join?code=\(code)")!
    }

    static func billURL(tripId: String, participantId: String) -> URL {
        URL(string: "\(fallbackBaseURL)/bill?tripId=\(tripId)&participantId=\(participantId)")!
    }

    static func extractInviteCode(from url: URL) -> String? {
        URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "code" })?.value
    }

    static func handle(url: URL, appState: AppState) {
        if let code = extractInviteCode(from: url) {
            Task {
                if let tripId = await resolveInvite(code: code) {
                    appState.pendingJoinTripId = tripId
                    if appState.isAuthenticated {
                        await TripJoinService.joinTrip(tripId: tripId, appState: appState)
                    }
                }
            }
        }
    }

    private static func randomCode() -> String {
        let chars = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<6).compactMap { _ in chars.randomElement() })
    }
}
