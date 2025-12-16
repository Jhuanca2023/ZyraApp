import Foundation

// MARK: - Belvo API Service
class BelvoAPIService {
    private let config: BelvoConfig
    private let session: URLSession
    
    init(config: BelvoConfig = .shared) {
        self.config = config
        
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 300
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Authentication
    private func createAuthHeader() -> String {
        let credentials = "\(config.secretId):\(config.secretPassword)"
        guard let credentialsData = credentials.data(using: .utf8) else { return "" }
        return "Basic \(credentialsData.base64EncodedString())"
    }
    
    // MARK: - Generic Request
    private func makeRequest<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: [String: Any]? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(config.baseURL)\(endpoint)") else {
            throw BankingError.networkError
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(createAuthHeader(), forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw BankingError.networkError
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 {
                throw BankingError.authenticationFailed
            }
            throw BankingError.unknownError("HTTP \(httpResponse.statusCode)")
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            let formatter = DateFormatter()
            formatter.calendar = Calendar(identifier: .iso8601)
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            
            let formats = [
                "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
                "yyyy-MM-dd'T'HH:mm:ssZ",
                "yyyy-MM-dd"
            ]
            
            for format in formats {
                formatter.dateFormat = format
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
            
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Date string does not match any expected format: \(dateString)"
            )
        }
        return try decoder.decode(T.self, from: data)
    }
    
    // MARK: - Links
    func createLink(institution: String, username: String, password: String) async throws -> BankLink {
        let body: [String: Any] = [
            "institution": institution,
            "username": username,
            "password": password,
            "access_mode": "recurrent"
        ]
        return try await makeRequest(endpoint: "/api/links/", method: "POST", body: body)
    }
    
    func getLinks() async throws -> [BankLink] {
        struct Response: Codable {
            let results: [BankLink]
        }
        let response: Response = try await makeRequest(endpoint: "/api/links/")
        return response.results
    }
    
    func deleteLink(linkId: String) async throws {
        _ = try await makeRequest(endpoint: "/api/links/\(linkId)/", method: "DELETE") as EmptyResponse
    }
    
    // MARK: - Accounts
    func getAccounts(linkId: String) async throws -> [BankAccount] {
        struct Response: Codable {
            let results: [BankAccount]
        }
        let response: Response = try await makeRequest(endpoint: "/api/accounts/?link=\(linkId)")
        return response.results
    }
    
    func getAllAccounts() async throws -> [BankAccount] {
        struct Response: Codable {
            let results: [BankAccount]
        }
        let response: Response = try await makeRequest(endpoint: "/api/accounts/")
        return response.results
    }
    
    // MARK: - Transactions
    func getTransactions(accountId: String, dateFrom: String, dateTo: String) async throws -> [BankTransaction] {
        let endpoint = "/api/transactions/?account=\(accountId)&date_from=\(dateFrom)&date_to=\(dateTo)"
        struct Response: Codable {
            let results: [BankTransaction]
        }
        let response: Response = try await makeRequest(endpoint: endpoint)
        return response.results
    }
    
    // MARK: - Institutions
    func getInstitutions(country: String) async throws -> [Institution] {
        struct Response: Codable {
            let results: [Institution]
        }
        let response: Response = try await makeRequest(endpoint: "/api/institutions/?country=\(country)")
        return response.results
    }
    
    // MARK: - Widget Access Token
    func createWidgetToken(link: String? = nil) async throws -> String {
        var body: [String: Any] = [
            "scopes": ["read_links", "write_links", "read_accounts", "read_transactions"]
        ]
        if let link = link {
            body["link"] = link
        }
        
        struct TokenResponse: Codable {
            let access: String
        }
        let response: TokenResponse = try await makeRequest(endpoint: "/api/token/", method: "POST", body: body)
        return response.access
    }
}

// MARK: - Empty Response
private struct EmptyResponse: Codable {}
