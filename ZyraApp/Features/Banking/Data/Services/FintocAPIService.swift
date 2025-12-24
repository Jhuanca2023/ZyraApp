import Foundation

class FintocAPIService {
    private let config = FintocConfig.shared
    private let session = URLSession.shared
    
 
    
    func createLinkToken() async throws -> String {
        
        let url = URL(string: "\(config.apiBaseURL)/link_intents")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        
        let body: [String: Any] = [
            "product": "movements",
            "holder_type": "individual",
            "country": "cl"
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        
        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            if let errorString = String(data: data, encoding: .utf8) {
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
      
        if let responseString = String(data: data, encoding: .utf8) {
        }
        
        do {
            let tokenResponse = try JSONDecoder().decode(FintocLinkTokenResponse.self, from: data)
            return tokenResponse.widgetToken
        } catch {
            if let responseString = String(data: data, encoding: .utf8) {
            }
            throw FintocError.decodingError(error.localizedDescription)
        }
    }
    
    
    
    func getLinks() async throws -> [FintocLink] {
        
        let url = URL(string: "\(config.apiBaseURL)/links")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        
        guard httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let links = try JSONDecoder().decode([FintocLink].self, from: data)
        
        return links
    }
    
    func getLink(linkId: String) async throws -> FintocLink {
        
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
        
        return link
    }
    
    func deleteLink(linkId: String) async throws {
        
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
        
    }
    
  
    
    func getAccounts(linkId: String) async throws -> [FintocAccount] {
        
        let url = URL(string: "\(config.apiBaseURL)/links/\(linkId)/accounts")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(config.secretKey, forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw FintocError.networkError("Invalid response")
        }
        
        
        guard httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let accounts = try JSONDecoder().decode([FintocAccount].self, from: data)
        
        return accounts
    }
    
  
    
    func getTransactions(linkId: String, accountId: String, since: String? = nil, until: String? = nil) async throws -> [FintocTransaction] {
        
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
        
        
        guard httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
            }
            throw FintocError.networkError("Status code: \(httpResponse.statusCode)")
        }
        
        let transactions = try JSONDecoder().decode([FintocTransaction].self, from: data)
        
        return transactions
    }
}
