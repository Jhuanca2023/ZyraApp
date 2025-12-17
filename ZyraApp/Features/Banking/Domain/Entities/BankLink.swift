import Foundation

// MARK: - Link Status
enum LinkStatus: String, Codable {
    case valid = "valid"
    case invalid = "invalid"
    case unconfirmed = "unconfirmed"
    case tokenRequired = "token_required"
}

// MARK: - Link Access Mode
enum LinkAccessMode: String, Codable {
    case single = "single"
    case recurrent = "recurrent"
}

// MARK: - Bank Link Entity
struct BankLink: Identifiable, Codable, Equatable {
    let id: String
    let institution: String
    let institutionName: String
    let institutionType: String
    let accessMode: LinkAccessMode
    let status: LinkStatus
    let createdAt: Date
    let createdBy: String
    let lastAccessedAt: Date?
    let externalId: String?
    let refreshRate: String?
    
    // Computed properties
    var isActive: Bool {
        status == .valid
    }
    
    var needsReconnection: Bool {
        status == .invalid || status == .tokenRequired
    }
    
    var displayStatus: String {
        switch status {
        case .valid:
            return "Conectado"
        case .invalid:
            return "Desconectado"
        case .unconfirmed:
            return "Pendiente"
        case .tokenRequired:
            return "Requiere autenticación"
        }
    }
    
    // MARK: - CodingKeys
    enum CodingKeys: String, CodingKey {
        case id
        case institution
        case institutionName = "institution_name"
        case institutionType = "institution_type"
        case accessMode = "access_mode"
        case status
        case createdAt = "created_at"
        case createdBy = "created_by"
        case lastAccessedAt = "last_accessed_at"
        case externalId = "external_id"
        case refreshRate = "refresh_rate"
    }
}

// MARK: - Mock Data Extension
extension BankLink {
    static var mockLinks: [BankLink] {
        [
            BankLink(
                id: "link_bcp_001",
                institution: "bcp_pe",
                institutionName: "Banco de Crédito del Perú",
                institutionType: "bank",
                accessMode: .recurrent,
                status: .valid,
                createdAt: Date().addingTimeInterval(-86400 * 30),
                createdBy: "user_001",
                lastAccessedAt: Date().addingTimeInterval(-3600),
                externalId: "ext_bcp_001",
                refreshRate: "24h"
            ),
            BankLink(
                id: "link_interbank_001",
                institution: "interbank_pe",
                institutionName: "Interbank",
                institutionType: "bank",
                accessMode: .recurrent,
                status: .valid,
                createdAt: Date().addingTimeInterval(-86400 * 15),
                createdBy: "user_001",
                lastAccessedAt: Date().addingTimeInterval(-7200),
                externalId: "ext_interbank_001",
                refreshRate: "24h"
            ),
            BankLink(
                id: "link_bbva_001",
                institution: "bbva_pe",
                institutionName: "BBVA Continental",
                institutionType: "bank",
                accessMode: .recurrent,
                status: .invalid,
                createdAt: Date().addingTimeInterval(-86400 * 60),
                createdBy: "user_001",
                lastAccessedAt: Date().addingTimeInterval(-86400 * 10),
                externalId: "ext_bbva_001",
                refreshRate: "24h"
            )
        ]
    }
}
