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
    let institutionName: String?
    let institutionType: String?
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
    
    // MARK: - Custom Decoding
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        
        // Handle institution as String or Object
        if let institutionString = try? container.decode(String.self, forKey: .institution) {
            institution = institutionString
        } else {
            struct InstitutionData: Codable {
                let name: String
            }
            let institutionData = try container.decode(InstitutionData.self, forKey: .institution)
            institution = institutionData.name
        }
        
        institutionName = try container.decodeIfPresent(String.self, forKey: .institutionName)
        institutionType = try container.decodeIfPresent(String.self, forKey: .institutionType)
        accessMode = try container.decode(LinkAccessMode.self, forKey: .accessMode)
        status = try container.decode(LinkStatus.self, forKey: .status)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        createdBy = try container.decode(String.self, forKey: .createdBy)
        lastAccessedAt = try container.decodeIfPresent(Date.self, forKey: .lastAccessedAt)
        externalId = try container.decodeIfPresent(String.self, forKey: .externalId)
        refreshRate = try container.decodeIfPresent(String.self, forKey: .refreshRate)
    }
    
    // Default init for mocks
    init(id: String, institution: String, institutionName: String?, institutionType: String?, accessMode: LinkAccessMode, status: LinkStatus, createdAt: Date, createdBy: String, lastAccessedAt: Date?, externalId: String?, refreshRate: String?) {
        self.id = id
        self.institution = institution
        self.institutionName = institutionName
        self.institutionType = institutionType
        self.accessMode = accessMode
        self.status = status
        self.createdAt = createdAt
        self.createdBy = createdBy
        self.lastAccessedAt = lastAccessedAt
        self.externalId = externalId
        self.refreshRate = refreshRate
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
