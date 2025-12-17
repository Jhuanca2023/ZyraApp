import Foundation

enum CategoryMatchType: String, Codable {
    case exact
    case contains
    case startsWith
}

struct CategoryRule: Identifiable, Codable {
    var id: String = UUID().uuidString
    var keyword: String
    var categoryId: String // Name of the category
    var icon: String
    var matchType: CategoryMatchType = .contains
    var priority: Int = 1 // Higher priority rules are checked first
}
