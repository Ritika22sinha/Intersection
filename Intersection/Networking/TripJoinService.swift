import Foundation
import FirebaseAuth
import FirebaseFirestore

enum TripJoinService {
    static func joinTrip(tripId: String, appState: AppState) async {
        let user: User?
        if let current = appState.currentUser {
            user = current
        } else {
            user = await fetchCurrentUser()
        }
        guard let user else { return }

        let tripRef = FirebaseService.db.collection("trips").document(tripId)
        let participant: [String: Any] = [
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "role": ParticipantRole.member.rawValue
        ]
        do {
            try await tripRef.updateData([
                "memberIds": FieldValue.arrayUnion([user.id]),
                "participants": FieldValue.arrayUnion([participant])
            ])
            FirebaseService.log("trip_joined")
            appState.pendingJoinTripId = nil
        } catch {
            // no-op for now
        }
    }

    private static func fetchCurrentUser() async -> User? {
        guard let firebaseUser = FirebaseService.auth.currentUser else { return nil }
        let uid = firebaseUser.uid
        let doc = try? await FirebaseService.db.collection("users").document(uid).getDocument()
        if let data = doc?.data(),
           let name = data["name"] as? String,
           let email = data["email"] as? String {
            return User(id: uid, name: name, email: email, defaultCurrency: "")
        }
        return User(id: uid, name: firebaseUser.displayName ?? "", email: firebaseUser.email ?? "", defaultCurrency: "")
    }
}
