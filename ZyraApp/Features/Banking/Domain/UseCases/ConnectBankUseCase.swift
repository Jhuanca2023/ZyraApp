import Foundation

// MARK: - Connect Bank Use Case
class ConnectBankUseCase {
    private let repository: BankingRepository
    
    init(repository: BankingRepository) {
        self.repository = repository
    }
    
    func execute(institution: String, credentials: [String: String]) async throws -> BankLink {
        // Validate credentials
        guard !credentials.isEmpty else {
            throw BankingError.invalidCredentials
        }
        
        // Create link with institution
        let link = try await repository.createLink(institution: institution, credentials: credentials)
        
        // After successful link creation, sync initial data
        _ = try? await repository.syncTransactions(linkId: link.id)
        
        return link
    }
}

// MARK: - Banking Error
enum BankingError: LocalizedError {
    case invalidCredentials
    case linkNotFound
    case institutionNotAvailable
    case networkError
    case authenticationFailed
    case invalidMFA
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Las credenciales proporcionadas no son válidas"
        case .linkNotFound:
            return "No se encontró la conexión bancaria"
        case .institutionNotAvailable:
            return "La institución bancaria no está disponible"
        case .networkError:
            return "Error de conexión. Verifica tu internet"
        case .authenticationFailed:
            return "Error de autenticación. Verifica tus credenciales"
        case .invalidMFA:
            return "Código de verificación inválido"
        case .unknownError(let message):
            return "Error: \(message)"
        }
    }
}
