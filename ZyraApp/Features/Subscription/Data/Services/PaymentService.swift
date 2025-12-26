import Foundation
import FirebaseFunctions
import FirebaseAuth

class PaymentService {
    private let functions = Functions.functions()
    
    
    
    func createPaymentIntent(amount: Int = 999, currency: String = "usd") async throws -> PaymentIntentResponse {
        guard let currentUser = Auth.auth().currentUser else {
            throw PaymentError.networkError("Usuario no autenticado")
        }

        do {
            _ = try await currentUser.getIDTokenResult(forcingRefresh: true)
        } catch {
            throw PaymentError.networkError("Error de autenticación: \(error.localizedDescription)")
        }

        let callable = functions.httpsCallable("createPaymentIntent")
        
        do {
            let result = try await callable.call([
                "amount": amount,
                "currency": currency
            ])
            
            guard let data = result.data as? [String: Any],
                  let clientSecret = data["clientSecret"] as? String,
                  let customerId = data["customerId"] as? String else {
                throw PaymentError.invalidResponse
            }

            return PaymentIntentResponse(
                clientSecret: clientSecret,
                customerId: customerId
            )
        } catch {
            throw PaymentError.networkError(error.localizedDescription)
        }
    }
    
    
    
    func confirmPremiumSubscription(paymentIntentId: String) async throws {
        let callable = functions.httpsCallable("createPremiumSubscription")
        
        do {
            let result = try await callable.call([
                "paymentIntentId": paymentIntentId
            ])
            
            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool,
                  success == true else {
                throw PaymentError.subscriptionFailed
            }
        } catch {
            throw PaymentError.networkError(error.localizedDescription)
        }
    }
    
   
    
    func cancelSubscription() async throws {
        let callable = functions.httpsCallable("cancelPremiumSubscription")
        
        do {
            let result = try await callable.call()
            
            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool,
                  success == true else {
                throw PaymentError.cancellationFailed
            }
        } catch {
            throw PaymentError.networkError(error.localizedDescription)
        }
    }
}



struct PaymentIntentResponse {
    let clientSecret: String
    let customerId: String
}



enum PaymentError: LocalizedError {
    case invalidResponse
    case networkError(String)
    case paymentFailed
    case subscriptionFailed
    case cancellationFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Respuesta inválida del servidor"
        case .networkError(let message):
            return "Error de red: \(message)"
        case .paymentFailed:
            return "El pago no pudo ser procesado"
        case .subscriptionFailed:
            return "No se pudo activar la suscripción Premium"
        case .cancellationFailed:
            return "No se pudo cancelar la suscripción"
        }
    }
}
