import Foundation

struct User: Codable {
    let id: String
    let email: String
    let username: String
    let createdAt: Date
    
    init(id: String, email: String, username: String, createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.username = username
        self.createdAt = createdAt
    }
}
