import Foundation

class FintocAPIService {
    private let config = FintocConfig.shared
    private let session = URLSession.shared
    private let linkTokenStoreKey = "fintoc.linkTokensByLinkId"
    
 
    
    func createLinkToken() async throws -> String {
        print("🔗 [Fintoc] Creating link token...")
        
        let url = URL(string: "\(config.apiBaseURL)/link_intents")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        
        let body: [String: Any] = [
            "product": "movements",
            "holder_type": "individual",
            "country": config.country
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

        if let linkToken = getStoredLinkToken(for: linkId) {
            return try await getLinkByToken(linkToken: linkToken)
        }

        throw FintocError.invalidToken
    }

    func exchange(exchangeToken: String) async throws -> FintocLink {
        print("🔁 [Fintoc] Exchanging exchange_token for Link...")

        do {
            let url = URL(string: "\(config.apiBaseURL)/links/exchange")!
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")

            let body: [String: Any] = [
                "exchange_token": exchangeToken
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw FintocError.networkError("Invalid response")
            }

            print("📡 [Fintoc] Exchange response: \(httpResponse.statusCode)")

            guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
                if [404, 405, 422].contains(httpResponse.statusCode) {
                    throw FintocError.networkError("Retry exchange with GET")
                }
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ [Fintoc] Error: \(errorString)")
                }
                throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
            }

            let link = try JSONDecoder().decode(FintocLink.self, from: data)
            if let linkToken = link.linkToken {
                storeLinkToken(linkToken, for: link.id)
            }
            print("✅ [Fintoc] Exchange succeeded")
            return link
        } catch {
            var urlComponents = URLComponents(string: "\(config.apiBaseURL)/links/exchange")!
            urlComponents.queryItems = [
                URLQueryItem(name: "exchange_token", value: exchangeToken)
            ]

            guard let url = urlComponents.url else {
                throw error
            }

            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")

            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw FintocError.networkError("Invalid response")
            }

            print("📡 [Fintoc] Exchange(GET) response: \(httpResponse.statusCode)")

            guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("❌ [Fintoc] Error: \(errorString)")
                }
                throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
            }

            let link = try JSONDecoder().decode(FintocLink.self, from: data)
            if let linkToken = link.linkToken {
                storeLinkToken(linkToken, for: link.id)
            }
            print("✅ [Fintoc] Exchange succeeded")
            return link
        }
    }
    
    func deleteLink(linkId: String) async throws {
        print("🗑️ [Fintoc] Deleting link: \(linkId)")

        let identifier = getStoredLinkToken(for: linkId) ?? linkId
        let url = URL(string: "\(config.apiBaseURL)/links/\(identifier)")!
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
    
  
    
    func getAccounts(linkId: String) async throws -> [FintocAccount] {
        print("💳 [Fintoc] Fetching accounts for link: \(linkId)")

        if let linkToken = getStoredLinkToken(for: linkId) {
            let link = try await getLinkByToken(linkToken: linkToken)
            let accounts = link.accounts ?? []
            print("✅ [Fintoc] Fetched \(accounts.count) accounts")
            return accounts
        }

        throw FintocError.invalidToken
    }
    
  
    
    func getTransactions(linkId: String, accountId: String, since: String? = nil, until: String? = nil) async throws -> [FintocTransaction] {
        print("💰 [Fintoc] Fetching transactions for account: \(accountId)")

        guard let linkToken = getStoredLinkToken(for: linkId) else {
            throw FintocError.invalidToken
        }

        var urlComponents = URLComponents(string: "\(config.apiBaseURL)/accounts/\(accountId)/movements")!
        
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "link_token", value: linkToken)
        ]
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

    private func storeLinkToken(_ linkToken: String, for linkId: String) {
        var dict = (UserDefaults.standard.dictionary(forKey: linkTokenStoreKey) as? [String: String]) ?? [:]
        dict[linkId] = linkToken
        UserDefaults.standard.set(dict, forKey: linkTokenStoreKey)
    }

    func getStoredLinkToken(for linkId: String) -> String? {
        let dict = (UserDefaults.standard.dictionary(forKey: linkTokenStoreKey) as? [String: String]) ?? [:]
        return dict[linkId]
    }

    private func getLinkByToken(linkToken: String) async throws -> FintocLink {
        print("🔗 [Fintoc] Fetching link by link_token")

        let url = URL(string: "\(config.apiBaseURL)/links/\(linkToken)")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }

        guard httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ [Fintoc] Error: \(errorString)")
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }

        let link = try JSONDecoder().decode(FintocLink.self, from: data)
        print("✅ [Fintoc] Link fetched")
        return link
    }
}
