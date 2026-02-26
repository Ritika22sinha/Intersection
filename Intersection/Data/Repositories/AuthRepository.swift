import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirebaseAuthRepository: AuthRepositoryProtocol {
    func login(email: String, password: String) async throws -> User {
        let result = try await FirebaseService.auth.signIn(withEmail: email, password: password)
        let uid = result.user.uid
        let snap = try await FirebaseService.db.collection("users").document(uid).getDocument()
        if let data = snap.data(),
           let name = data["name"] as? String,
           let email = data["email"] as? String {
            return User(id: uid, name: name, email: email, defaultCurrency: "")
        }
        return User(id: uid, name: result.user.displayName ?? "", email: result.user.email ?? email, defaultCurrency: "")
    }

    func signup(name: String, email: String, password: String) async throws -> User {
        let result = try await FirebaseService.auth.createUser(withEmail: email, password: password)
        let uid = result.user.uid
        let data: [String: Any] = [
            "name": name,
            "email": email,
            "createdAt": Timestamp(date: Date())
        ]
        try await FirebaseService.db.collection("users").document(uid).setData(data)
        return User(id: uid, name: name, email: email, defaultCurrency: "")
    }
}
