import Foundation
import FirebaseFunctions

class PaymentService {
    private let functions = Functions.functions()
    
    // MARK: - Create Payment Intent
    
    func createPaymentIntent(amount: Int = 999, currency: String = "usd") async throws -> PaymentIntentResponse {
        print("💳 [PaymentService] Creating payment intent...")
        
        let callable = functions.httpsCallable("createPaymentIntent")
        
        do {
            let result = try await callable.call([
                "amount": amount,
                "currency": currency
            ])
            
            guard let data = result.data as? [String: Any],
                  let clientSecret = data["clientSecret"] as? String,
                  let customerId = data["customerId"] as? String else {
                print("❌ [PaymentService] Invalid response format")
                throw PaymentError.invalidResponse
            }
            
            print("✅ [PaymentService] Payment intent created")
            
            return PaymentIntentResponse(
                clientSecret: clientSecret,
                customerId: customerId
            )
        } catch {
            print("❌ [PaymentService] Error: \(error.localizedDescription)")
            throw PaymentError.networkError(error.localizedDescription)
        }
    }
    
    // MARK: - Confirm Premium Subscription
    
    func confirmPremiumSubscription(paymentIntentId: String) async throws {
        print("💎 [PaymentService] Confirming premium subscription...")
        
        let callable = functions.httpsCallable("createPremiumSubscription")
        
        do {
            let result = try await callable.call([
                "paymentIntentId": paymentIntentId
            ])
            
            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool,
                  success == true else {
                print("❌ [PaymentService] Subscription confirmation failed")
                throw PaymentError.subscriptionFailed
            }
            
            print("✅ [PaymentService] Premium subscription confirmed")
        } catch {
            print("❌ [PaymentService] Error: \(error.localizedDescription)")
            throw PaymentError.networkError(error.localizedDescription)
        }
    }
    
    // MARK: - Cancel Subscription
    
    func cancelSubscription() async throws {
        print("❌ [PaymentService] Canceling subscription...")
        
        let callable = functions.httpsCallable("cancelPremiumSubscription")
        
        do {
            let result = try await callable.call()
            
            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool,
                  success == true else {
                print("❌ [PaymentService] Cancellation failed")
                throw PaymentError.cancellationFailed
            }
            
            print("✅ [PaymentService] Subscription canceled")
        } catch {
            print("❌ [PaymentService] Error: \(error.localizedDescription)")
            throw PaymentError.networkError(error.localizedDescription)
        }
    }
}

// MARK: - Response Models

struct PaymentIntentResponse {
    let clientSecret: String
    let customerId: String
}

// MARK: - Payment Errors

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
