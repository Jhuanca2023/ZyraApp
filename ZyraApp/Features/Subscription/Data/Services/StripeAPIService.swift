import Foundation

class StripeAPIService {
    private let config = StripeConfig.shared
    private let session = URLSession.shared
    
    // MARK: - Customer Management
    
    func createCustomer(email: String, name: String) async throws -> StripeCustomer {
        print("👤 [Stripe] Creating customer...")
        
        let url = URL(string: "\(config.apiBaseURL)/customers")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(config.secretKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = "email=\(email.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&name=\(name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        request.httpBody = bodyString.data(using: .utf8)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw StripeAPIError.invalidResponse
        }
        
        print("📡 [Stripe] Customer response: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(StripeError.self, from: data) {
                throw StripeAPIError.apiError(errorResponse.error.message)
            }
            throw StripeAPIError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let customer = try JSONDecoder().decode(StripeCustomer.self, from: data)
        print("✅ [Stripe] Customer created: \(customer.id)")
        
        return customer
    }
    
    func getCustomer(customerId: String) async throws -> StripeCustomer {
        print("👤 [Stripe] Fetching customer: \(customerId)")
        
        let url = URL(string: "\(config.apiBaseURL)/customers/\(customerId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(config.secretKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw StripeAPIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(StripeError.self, from: data) {
                throw StripeAPIError.apiError(errorResponse.error.message)
            }
            throw StripeAPIError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let customer = try JSONDecoder().decode(StripeCustomer.self, from: data)
        print("✅ [Stripe] Customer fetched: \(customer.id)")
        
        return customer
    }
    
    // MARK: - Subscription Management
    
    func createSubscription(customerId: String, priceId: String) async throws -> StripeSubscription {
        print("💳 [Stripe] Creating subscription...")
        
        let url = URL(string: "\(config.apiBaseURL)/subscriptions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(config.secretKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = "customer=\(customerId)&items[0][price]=\(priceId)"
        request.httpBody = bodyString.data(using: .utf8)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw StripeAPIError.invalidResponse
        }
        
        print("📡 [Stripe] Subscription response: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(StripeError.self, from: data) {
                throw StripeAPIError.apiError(errorResponse.error.message)
            }
            throw StripeAPIError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let subscription = try JSONDecoder().decode(StripeSubscription.self, from: data)
        print("✅ [Stripe] Subscription created: \(subscription.id)")
        
        return subscription
    }
    
    func getSubscription(subscriptionId: String) async throws -> StripeSubscription {
        print("💳 [Stripe] Fetching subscription: \(subscriptionId)")
        
        let url = URL(string: "\(config.apiBaseURL)/subscriptions/\(subscriptionId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(config.secretKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw StripeAPIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(StripeError.self, from: data) {
                throw StripeAPIError.apiError(errorResponse.error.message)
            }
            throw StripeAPIError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let subscription = try JSONDecoder().decode(StripeSubscription.self, from: data)
        print("✅ [Stripe] Subscription fetched: \(subscription.id)")
        
        return subscription
    }
    
    func cancelSubscription(subscriptionId: String) async throws -> StripeSubscription {
        print("❌ [Stripe] Canceling subscription: \(subscriptionId)")
        
        let url = URL(string: "\(config.apiBaseURL)/subscriptions/\(subscriptionId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(config.secretKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw StripeAPIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(StripeError.self, from: data) {
                throw StripeAPIError.apiError(errorResponse.error.message)
            }
            throw StripeAPIError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let subscription = try JSONDecoder().decode(StripeSubscription.self, from: data)
        print("✅ [Stripe] Subscription canceled: \(subscription.id)")
        
        return subscription
    }
    
    // MARK: - Payment Intent
    
    func createPaymentIntent(amount: Int, currency: String = "usd", customerId: String) async throws -> StripePaymentIntent {
        print("💰 [Stripe] Creating payment intent...")
        
        let url = URL(string: "\(config.apiBaseURL)/payment_intents")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(config.secretKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = "amount=\(amount)&currency=\(currency)&customer=\(customerId)"
        request.httpBody = bodyString.data(using: .utf8)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw StripeAPIError.invalidResponse
        }
        
        print("📡 [Stripe] Payment intent response: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(StripeError.self, from: data) {
                throw StripeAPIError.apiError(errorResponse.error.message)
            }
            throw StripeAPIError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let paymentIntent = try JSONDecoder().decode(StripePaymentIntent.self, from: data)
        print("✅ [Stripe] Payment intent created: \(paymentIntent.id)")
        
        return paymentIntent
    }
}
