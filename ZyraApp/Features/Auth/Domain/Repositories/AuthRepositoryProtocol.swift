import Foundation
import Combine

protocol AuthRepositoryProtocol {
    func login(email: String, password: String) async throws -> User
    func signUp(email: String, password: String, username: String) async throws -> User
    @MainActor func signInWithGoogle() async throws -> User
    @MainActor func signInWithFacebook() async throws -> User
    func sendEmailVerification() async throws -> Bool
    func sendPasswordReset(email: String) async throws -> Bool
    func signOut() throws
    var currentUser: User? { get }
}
