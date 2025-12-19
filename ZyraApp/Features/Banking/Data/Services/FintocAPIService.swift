import Foundation

class FintocAPIService {
    private let config = FintocConfig.shared
    private let session = URLSession.shared
    
    // MARK: - Link Token
    
    func createLinkToken() async throws -> String {
        print("🔗 [Fintoc] Creating link token...")
        
        let url = URL(string: "\(config.apiBaseURL)/link_intents")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        // Fintoc requires 'product', 'holder_type', and 'country' parameters
        let body: [String: Any] = [
            "product": "movements",
            "holder_type": "individual",
            "country": "pe"
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        print("📡 [Fintoc] Link token response: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ [Fintoc] Error: \(errorString)")
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        // Debug: Print raw response
        if let responseString = String(data: data, encoding: .utf8) {
            print("📄 [Fintoc] Raw response: \(responseString)")
        }
        
        do {
            let tokenResponse = try JSONDecoder().decode(FintocLinkTokenResponse.self, from: data)
            print("✅ [Fintoc] Widget token created: \(tokenResponse.widgetToken)")
            return tokenResponse.widgetToken
        } catch {
            print("❌ [Fintoc] Decoding error: \(error)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("📄 [Fintoc] Response was: \(responseString)")
            }
            throw FintocError.decodingError(error.localizedDescription)
        }
    }
    
    // MARK: - Links
    
    func getLinks() async throws -> [FintocLink] {
        print("🔗 [Fintoc] Fetching links...")
        
        let url = URL(string: "\(config.apiBaseURL)/links")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        print("📡 [Fintoc] Links response: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ [Fintoc] Error: \(errorString)")
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let links = try JSONDecoder().decode([FintocLink].self, from: data)
        print("✅ [Fintoc] Fetched \(links.count) links")
        
        return links
    }
    
    func getLink(linkId: String) async throws -> FintocLink {
        print("🔗 [Fintoc] Fetching link: \(linkId)")
        
        let url = URL(string: "\(config.apiBaseURL)/links/\(linkId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        guard httpResponse.statusCode == 200 else {
            throw FintocError.linkNotFound
        }
        
        let link = try JSONDecoder().decode(FintocLink.self, from: data)
        print("✅ [Fintoc] Link fetched")
        
        return link
    }
    
    func deleteLink(linkId: String) async throws {
        print("🗑️ [Fintoc] Deleting link: \(linkId)")
        
        let url = URL(string: "\(config.apiBaseURL)/links/\(linkId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        guard httpResponse.statusCode == 204 else {
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        print("✅ [Fintoc] Link deleted")
    }
    
    // MARK: - Accounts
    
    func getAccounts(linkId: String) async throws -> [FintocAccount] {
        print("💳 [Fintoc] Fetching accounts for link: \(linkId)")
        
        let url = URL(string: "\(config.apiBaseURL)/links/\(linkId)/accounts")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        print("📡 [Fintoc] Accounts response: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ [Fintoc] Error: \(errorString)")
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let accounts = try JSONDecoder().decode([FintocAccount].self, from: data)
        print("✅ [Fintoc] Fetched \(accounts.count) accounts")
        
        return accounts
    }
    
    // MARK: - Transactions
    
    func getTransactions(linkId: String, accountId: String, since: String? = nil, until: String? = nil) async throws -> [FintocTransaction] {
        print("💰 [Fintoc] Fetching transactions for account: \(accountId)")
        
        var urlComponents = URLComponents(string: "\(config.apiBaseURL)/links/\(linkId)/accounts/\(accountId)/transactions")!
        
        var queryItems: [URLQueryItem] = []
        if let since = since {
            queryItems.append(URLQueryItem(name: "since", value: since))
        }
        if let until = until {
            queryItems.append(URLQueryItem(name: "until", value: until))
        }
        if !queryItems.isEmpty {
            urlComponents.queryItems = queryItems
        }
        
        guard let url = urlComponents.url else {
            throw FintocError.networkError("Invalid URL")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        print("📡 [Fintoc] Transactions response: \(httpResponse.statusCode)")
        
        guard httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ [Fintoc] Error: \(errorString)")
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let transactions = try JSONDecoder().decode([FintocTransaction].self, from: data)
        print("✅ [Fintoc] Fetched \(transactions.count) transactions")
        
        return transactions
    }
}
