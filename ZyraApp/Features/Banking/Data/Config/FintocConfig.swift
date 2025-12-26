import Foundation

struct FintocConfig {
    static let shared = FintocConfig()
    
    private init() {}
    
    // Test credentials
    let publicKey = "pk_test_aPULyNwu1NMGuE8Uk5nWzcnxHGUWT1z4eeZzhitD4gU"
    let secretKey = "sk_test_mSf4vKYWxxC3q3Gv9eeuyyKypjpLb253T_yQiUNsATw"
    
    // API endpoints
    let apiBaseURL = "https://api.fintoc.com/v1"
    let widgetURL = "https://widget.fintoc.com/"
    let country = "cl"
    
    var isTest: Bool {
        return publicKey.contains("test")
    }
}
