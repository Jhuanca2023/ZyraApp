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
        configuration.waitsForConnectivity = true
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
            print("❌ [BelvoAPI] Invalid URL: \(config.baseURL)\(endpoint)")
            throw BankingError.networkError
        }
        
        print("🌐 [BelvoAPI] \(method) \(url)")
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(createAuthHeader(), forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            print("❌ [BelvoAPI] Network error for \(endpoint): \(error.localizedDescription)")
            throw BankingError.networkError
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ [BelvoAPI] Invalid HTTP response for \(endpoint)")
            throw BankingError.networkError
        }
        
        print("📡 [BelvoAPI] Response status: \(httpResponse.statusCode) for \(endpoint)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 {
                print("❌ [BelvoAPI] Authentication failed (401) for \(endpoint)")
                throw BankingError.authenticationFailed
            }
            if httpResponse.statusCode == 428 {
                print("❌ [BelvoAPI] MFA required (428) for \(endpoint)")
                throw BankingError.invalidMFA
            }
            if let belvoErrors = try? JSONDecoder().decode([BelvoAPIError].self, from: data),
               let first = belvoErrors.first {
                if first.field == "institution" {
                    print("❌ [BelvoAPI] Institution not available: \(first.message)")
                    throw BankingError.institutionNotAvailable
                }
                if first.code == "required" && first.field == "mfa_token" {
                    print("❌ [BelvoAPI] Invalid MFA token required")
                    throw BankingError.invalidMFA
                }
                let fieldInfo = first.field != nil ? " (campo: \(first.field!))" : ""
                print("❌ [BelvoAPI] API error: \(first.message)\(fieldInfo)")
                throw BankingError.unknownError("HTTP \(httpResponse.statusCode): \(first.message)\(fieldInfo)")
            }
            print("❌ [BelvoAPI] HTTP error \(httpResponse.statusCode) for \(endpoint)")
            throw BankingError.unknownError("HTTP \(httpResponse.statusCode)")
        }
        
        // Handle 204 No Content (successful DELETE operations)
        if httpResponse.statusCode == 204 {
            print("✅ [BelvoAPI] Successfully completed \(method) \(endpoint) (204 No Content)")
            return EmptyResponse() as! T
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
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSS",
                "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSS",
                "yyyy-MM-dd'T'HH:mm:ssZ",
                "yyyy-MM-dd'T'HH:mm:ss",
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
        
        do {
            let decoded = try decoder.decode(T.self, from: data)
            print("✅ [BelvoAPI] Successfully decoded response for \(endpoint)")
            return decoded
        } catch let decodingError as DecodingError {
            print("❌ [BelvoAPI] Decoding error for \(endpoint):")
            print("   Error: \(decodingError)")
            
            // Log the raw response for debugging
            if let rawString = String(data: data, encoding: .utf8) {
                let preview = rawString.prefix(500)
                print("   Raw response preview: \(preview)")
            }
            
            // Re-throw as a more user-friendly error
            throw BankingError.unknownError("Error al leer la respuesta del servidor. Por favor intenta de nuevo.")
        } catch {
            print("❌ [BelvoAPI] Unknown error decoding response for \(endpoint): \(error)")
            throw BankingError.unknownError("Error inesperado al procesar la respuesta.")
        }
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
    
    func getLinks(externalId: String? = nil) async throws -> [BankLink] {
        struct Response: Codable {
            let results: [BankLink]
        }
        var endpoint = "/api/links/"
        if let externalId = externalId {
            endpoint += "?external_id=\(externalId)"
        }
        let response: Response = try await makeRequest(endpoint: endpoint)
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
    
    func getAccountDetails(accountId: String) async throws -> BankAccount {
        return try await makeRequest(endpoint: "/api/accounts/\(accountId)/")
    }
    
    // MARK: - Transactions
    func getTransactions(accountId: String, linkId: String, dateFrom: String, dateTo: String) async throws -> [BankTransaction] {
        let endpoint = "/api/transactions/?link=\(linkId)&account=\(accountId)&date_from=\(dateFrom)&date_to=\(dateTo)"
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
    func createWidgetToken(link: String? = nil, externalId: String? = nil) async throws -> String {
        var body: [String: Any] = [
            "id": config.secretId,
            "password": config.secretPassword,
            "scopes": "read_institutions,write_links"
        ]
        if let link = link {
            body["link"] = link
        }
        if let externalId = externalId {
            body["external_id"] = externalId
        }
        
        struct TokenResponse: Codable {
            let access: String
        }
        let response: TokenResponse = try await makeRequest(endpoint: "/api/token/", method: "POST", body: body)
        return response.access
    }
    
    // MARK: - Widget URL
    func generateWidgetURL(token: String, country: String = "PE") -> URL? {
        // Don't use callback URLs - let the polling mechanism handle connection detection
        // This avoids Safari "invalid address" errors completely
        
        // Configure widget for sandbox testing (no country filter to show all test banks)
        var components = URLComponents(string: config.widgetURL)
        components?.queryItems = [
            URLQueryItem(name: "access_token", value: token),
            URLQueryItem(name: "locale", value: "es")
        ]
        
        return components?.url
    }
}

// MARK: - Empty Response
private struct EmptyResponse: Codable {}

// MARK: - Error Response
private struct BelvoAPIError: Decodable {
    let request_id: String?
    let message: String
    let code: String
    let field: String?
}
