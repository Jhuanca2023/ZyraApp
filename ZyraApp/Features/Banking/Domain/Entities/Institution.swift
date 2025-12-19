import Foundation

// MARK: - Institution Type
enum InstitutionType: String, Codable {
    case bank = "bank"
    case fiscal = "fiscal"
    case employment = "employment"
}

// MARK: - Institution Status
enum InstitutionStatus: String, Codable {
    case healthy = "healthy"
    case down = "down"
    case maintenance = "maintenance"
}

// MARK: - Institution Entity
struct Institution: Identifiable, Codable, Equatable {
    let id: Int
    let name: String
    let type: InstitutionType
    let code: String?  // Optional because some institutions don't have a code
    let country: String
    let website: String?
    let logo: String?
    let status: InstitutionStatus
    let primaryColor: String?
    let formFields: [FormField]?
    
    // MARK: - Form Field
    struct FormField: Codable, Equatable {
        let name: String
        let type: String
        let label: String?  // Optional because some institutions don't provide it
        let validation: String?
        let placeholder: String?
    }
    
    var isAvailable: Bool {
        status == .healthy
    }
    
    // MARK: - CodingKeys
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case type
        case code
        case country = "country_code"  // API uses country_code, we map to country
        case website
        case logo
        case status
        case primaryColor = "primary_color"
        case formFields = "form_fields"
    }
}

// MARK: - Mock Data Extension
extension Institution {
    static var peruanInstitutions: [Institution] {
        [
            Institution(
                id: 1001,
                name: "Banco de Crédito del Perú",
                type: .bank,
                code: "bcp_pe",
                country: "PE",
                website: "https://www.viabcp.com",
                logo: "bcp_logo",
                status: .healthy,
                primaryColor: "#002A8D",
                formFields: [
                    FormField(name: "username", type: "text", label: "Usuario", validation: nil, placeholder: "Ingresa tu usuario"),
                    FormField(name: "password", type: "password", label: "Contraseña", validation: nil, placeholder: "Contraseña")
                ]
            ),
            Institution(
                id: 1002,
                name: "Interbank",
                type: .bank,
                code: "interbank_pe",
                country: "PE",
                website: "https://www.interbank.pe",
                logo: "interbank_logo",
                status: .healthy,
                primaryColor: "#00A9E0",
                formFields: [
                    FormField(name: "document_number", type: "text", label: "DNI", validation: "\\d{8}", placeholder: "12345678"),
                    FormField(name: "password", type: "password", label: "Clave Internet", validation: nil, placeholder: "Clave")
                ]
            ),
            Institution(
                id: 1003,
                name: "BBVA Continental",
                type: .bank,
                code: "bbva_pe",
                country: "PE",
                website: "https://www.bbva.pe",
                logo: "bbva_logo",
                status: .healthy,
                primaryColor: "#004481",
                formFields: [
                    FormField(name: "document_number", type: "text", label: "DNI", validation: "\\d{8}", placeholder: "87654321"),
                    FormField(name: "password", type: "password", label: "Contraseña", validation: nil, placeholder: "Tu contraseña")
                ]
            ),
            Institution(
                id: 1004,
                name: "Scotiabank Perú",
                type: .bank,
                code: "scotiabank_pe",
                country: "PE",
                website: "https://www.scotiabank.com.pe",
                logo: "scotiabank_logo",
                status: .healthy,
                primaryColor: "#EC1C24",
                formFields: [
                    FormField(name: "username", type: "text", label: "Usuario", validation: nil, placeholder: "Usuario"),
                    FormField(name: "password", type: "password", label: "Contraseña", validation: nil, placeholder: "Contraseña")
                ]
            ),
            Institution(
                id: 1005,
                name: "Banco de la Nación",
                type: .bank,
                code: "nacion_pe",
                country: "PE",
                website: "https://www.bn.com.pe",
                logo: "nacion_logo",
                status: .healthy,
                primaryColor: "#0066CC",
                formFields: [
                    FormField(name: "card_number", type: "text", label: "Número de Tarjeta", validation: "\\d{16}", placeholder: "1234567890123456"),
                    FormField(name: "password", type: "password", label: "Clave", validation: nil, placeholder: "Clave de 6 dígitos")
                ]
            )
        ]
    }
}
