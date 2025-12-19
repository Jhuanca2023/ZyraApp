import Foundation

// MARK: - Banking Error
enum BankingError: LocalizedError {
    case invalidCredentials
    case linkNotFound
    case accountNotFound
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
        case .accountNotFound:
            return "No se encontró la cuenta bancaria"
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
