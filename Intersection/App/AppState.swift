import SwiftUI
import Observation
import FirebaseAuth
import FirebaseFirestore

@Observable
final class AppState {
    var isAuthenticated: Bool = false
    var selectedTab: MainTab = .trips
    var currentUser: User? = nil
    var prefersDarkMode: Bool = false
    var pendingJoinTripId: String? = nil

    private var authHandle: AuthStateDidChangeListenerHandle? = nil
    private var didStartListener = false

    func startAuthListener() {
        guard !didStartListener else { return }
        didStartListener = true
        authHandle = FirebaseService.auth.addStateDidChangeListener { [weak self] _, user in
            Task { await self?.loadUser(firebaseUser: user) }
        }
    }

    deinit {
        if let handle = authHandle {
            FirebaseService.auth.removeStateDidChangeListener(handle)
        }
    }

    @MainActor
    private func loadUser(firebaseUser: FirebaseAuth.User?) async {
        guard let firebaseUser else {
            currentUser = nil
            isAuthenticated = false
            return
        }
        isAuthenticated = true
        let uid = firebaseUser.uid
        let doc = try? await FirebaseService.db.collection("users").document(uid).getDocument()
        if let data = doc?.data(),
           let name = data["name"] as? String,
           let email = data["email"] as? String {
            currentUser = User(id: uid, name: name, email: email, defaultCurrency: "")
        } else {
            currentUser = User(id: uid, name: firebaseUser.displayName ?? "", email: firebaseUser.email ?? "", defaultCurrency: "")
        }
    }

    func signIn(user: User) {
        currentUser = user
        isAuthenticated = true
        if let tripId = pendingJoinTripId {
            Task { await TripJoinService.joinTrip(tripId: tripId, appState: self) }
        }
    }

    func signOut() {
        currentUser = nil
        isAuthenticated = false
        try? FirebaseService.auth.signOut()
    }
}

enum MainTab: Hashable {
    case trips
    case expenses
    case insights
    case settings
}
