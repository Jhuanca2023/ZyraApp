import Foundation

// MARK: - Belvo Configuration
enum BelvoEnvironment {
    case sandbox
    case production
    
    var baseURL: String {
        switch self {
        case .sandbox:
            return "https://sandbox.belvo.com"
        case .production:
            return "https://api.belvo.com"
        }
    }
    
    var widgetURL: String {
        switch self {
        case .sandbox:
            return "https://widget.sandbox.belvo.com"
        case .production:
            return "https://widget.belvo.com"
        }
    }
}

struct BelvoConfig {
    static var shared = BelvoConfig()
    
    // Environment
    var environment: BelvoEnvironment = .sandbox
    
    // Credentials (will be loaded from BelvoSecrets.plist)
    var secretId: String {
        loadSecret(key: "BELVO_SECRET_ID") ?? "sandbox_secret_id"
    }
    
    var secretPassword: String {
        loadSecret(key: "BELVO_SECRET_PASSWORD") ?? "sandbox_secret_password"
    }
    
    // URLs
    var baseURL: String {
        environment.baseURL
    }
    
    var widgetURL: String {
        environment.widgetURL
    }
    
    // MARK: - Load Secret from Plist
    private func loadSecret(key: String) -> String? {
        guard let path = Bundle.main.path(forResource: "BelvoSecrets", ofType: "plist"),
              let secrets = NSDictionary(contentsOfFile: path) as? [String: Any] else {
            return nil
        }
        return secrets[key] as? String
    }
    
    // MARK: - Mock Mode
    var isMockMode: Bool {
        // Use mock mode if credentials are not configured
        secretId == "sandbox_secret_id" || secretId.isEmpty
    }
}
