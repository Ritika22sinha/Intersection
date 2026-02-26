import Foundation
import Observation
import FirebaseAuth

@Observable
final class AuthViewModel {
    private let repository: AuthRepositoryProtocol

    var isLoading: Bool = false
    var errorMessage: String? = nil

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    @MainActor
    func login(email: String, password: String) async -> User? {
        isLoading = true
        defer { isLoading = false }
        do {
            let user = try await repository.login(email: email, password: password)
            errorMessage = nil
            return user
        } catch {
            errorMessage = mapAuthError(error)
            return nil
        }
    }

    @MainActor
    func signup(name: String, email: String, password: String) async -> User? {
        isLoading = true
        defer { isLoading = false }
        do {
            let user = try await repository.signup(name: name, email: email, password: password)
            errorMessage = nil
            return user
        } catch {
            errorMessage = mapAuthError(error)
            return nil
        }
    }

    private func mapAuthError(_ error: Error) -> String {
        let nsError = error as NSError
        let code = AuthErrorCode(rawValue: nsError.code)
        switch code {
        case .invalidEmail:
            return "The email address is not valid."
        case .wrongPassword:
            return "Incorrect password. Please try again."
        case .userNotFound:
            return "No account found with this email."
        case .emailAlreadyInUse:
            return "This email is already in use. Try signing in."
        case .weakPassword:
            return "Password is too weak. Use at least 6 characters."
        case .networkError:
            return "Network error. Check your connection and try again."
        case .tooManyRequests:
            return "Too many attempts. Please wait and try again."
        default:
            return "Authentication failed. Please try again."
        }
    }
}
