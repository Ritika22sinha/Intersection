import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseAnalytics

enum FirebaseService {
    static var auth: Auth { Auth.auth() }
    static var db: Firestore { Firestore.firestore() }

    static func log(_ name: String, parameters: [String: Any]? = nil) {
        Analytics.logEvent(name, parameters: parameters)
    }
}
