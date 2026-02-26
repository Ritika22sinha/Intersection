import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirebaseTripRepository: TripRepositoryProtocol {
    private var userId: String {
        FirebaseService.auth.currentUser?.uid ?? ""
    }

    func trips() async throws -> [Trip] {
        let snap = try await FirebaseService.db.collection("trips")
            .whereField("memberIds", arrayContains: userId)
            .getDocuments()

        return snap.documents.compactMap { doc in
            let data = doc.data()
            guard
                let name = data["name"] as? String,
                let description = data["description"] as? String,
                let start = (data["startDate"] as? Timestamp)?.dateValue(),
                let end = (data["endDate"] as? Timestamp)?.dateValue()
            else { return nil }

            let participants = (data["participants"] as? [[String: Any]] ?? []).compactMap { p -> Participant? in
                guard let id = p["id"] as? String,
                      let name = p["name"] as? String,
                      let email = p["email"] as? String,
                      let role = p["role"] as? String
                else { return nil }
                return Participant(id: id, name: name, email: email, role: ParticipantRole(rawValue: role) ?? .member)
            }

            return Trip(
                id: doc.documentID,
                name: name,
                description: description,
                startDate: start,
                endDate: end,
                baseCurrency: "",
                participants: participants,
                totalSpent: 0
            )
        }
    }

    func trip(id: String) async throws -> Trip {
        let doc = try await FirebaseService.db.collection("trips").document(id).getDocument()
        let data = doc.data() ?? [:]
        let name = data["name"] as? String ?? ""
        let description = data["description"] as? String ?? ""
        let start = (data["startDate"] as? Timestamp)?.dateValue() ?? Date()
        let end = (data["endDate"] as? Timestamp)?.dateValue() ?? Date()
        let participants = (data["participants"] as? [[String: Any]] ?? []).compactMap { p -> Participant? in
            guard let id = p["id"] as? String,
                  let name = p["name"] as? String,
                  let email = p["email"] as? String,
                  let role = p["role"] as? String
            else { return nil }
            return Participant(id: id, name: name, email: email, role: ParticipantRole(rawValue: role) ?? .member)
        }
        return Trip(id: id, name: name, description: description, startDate: start, endDate: end, baseCurrency: "", participants: participants, totalSpent: 0)
    }

    func createTrip(_ trip: Trip) async throws {
        let participants = trip.participants.map { [
            "id": $0.id,
            "name": $0.name,
            "email": $0.email,
            "role": $0.role.rawValue
        ] }
        let memberIds = trip.participants.map { $0.id }
        let data: [String: Any] = [
            "name": trip.name,
            "description": trip.description,
            "startDate": Timestamp(date: trip.startDate),
            "endDate": Timestamp(date: trip.endDate),
            "participants": participants,
            "memberIds": memberIds,
            "ownerId": userId,
            "createdAt": Timestamp(date: Date())
        ]
        _ = try await FirebaseService.db.collection("trips").addDocument(data: data)
    }

    func deleteTrip(id: String) async throws {
        try await FirebaseService.db.collection("trips").document(id).delete()
    }
}
