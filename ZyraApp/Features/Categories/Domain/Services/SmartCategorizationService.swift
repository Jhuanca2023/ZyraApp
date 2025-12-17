import Foundation

class SmartCategorizationService {
    static let shared = SmartCategorizationService()
    
    private var rules: [CategoryRule] = []
    
    private init() {
        loadDefaultRules()
    }
    
    private func loadDefaultRules() {
        // Predefined rules for Peru / Common services
        rules = [
            // Transporte
            CategoryRule(keyword: "uber", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "cabify", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "didi", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "yangango", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "indriver", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "grifo", categoryId: "Transporte", icon: "⛽️", priority: 8),
            CategoryRule(keyword: "primax", categoryId: "Transporte", icon: "⛽️", priority: 8),
            CategoryRule(keyword: "repsol", categoryId: "Transporte", icon: "⛽️", priority: 8),
            
            // Alimentación
            CategoryRule(keyword: "rappi", categoryId: "Alimentación", icon: "🍔", priority: 10),
            CategoryRule(keyword: "pedidosya", categoryId: "Alimentación", icon: "🍔", priority: 10),
            CategoryRule(keyword: "starbucks", categoryId: "Alimentación", icon: "☕️", priority: 9),
            CategoryRule(keyword: "kfc", categoryId: "Alimentación", icon: "🍗", priority: 9),
            CategoryRule(keyword: "mcdonalds", categoryId: "Alimentación", icon: "🍔", priority: 9),
            CategoryRule(keyword: "bembos", categoryId: "Alimentación", icon: "🍔", priority: 9),
            CategoryRule(keyword: "restaurante", categoryId: "Alimentación", icon: "🍽️", priority: 5),
            
            // Compras / Supermercado
            CategoryRule(keyword: "tottus", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "plaza vea", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "metro", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "wong", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "vivanda", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "falabella", categoryId: "Compras", icon: "🛍️", priority: 9),
            CategoryRule(keyword: "ripley", categoryId: "Compras", icon: "🛍️", priority: 9),
            CategoryRule(keyword: "oechsle", categoryId: "Compras", icon: "🛍️", priority: 9),
            CategoryRule(keyword: "zara", categoryId: "Compras", icon: "👗", priority: 9),
            CategoryRule(keyword: "h&m", categoryId: "Compras", icon: "👗", priority: 9),
            
            // Entretenimiento
            CategoryRule(keyword: "netflix", categoryId: "Entretenimiento", icon: "🎬", priority: 10),
            CategoryRule(keyword: "spotify", categoryId: "Entretenimiento", icon: "🎵", priority: 10),
            CategoryRule(keyword: "cineplanet", categoryId: "Entretenimiento", icon: "🍿", priority: 10),
            CategoryRule(keyword: "cinemark", categoryId: "Entretenimiento", icon: "🍿", priority: 10),
            CategoryRule(keyword: "disney", categoryId: "Entretenimiento", icon: "📺", priority: 10),
            CategoryRule(keyword: "hbo", categoryId: "Entretenimiento", icon: "📺", priority: 10),
            CategoryRule(keyword: "steam", categoryId: "Entretenimiento", icon: "🎮", priority: 10),
            CategoryRule(keyword: "playstation", categoryId: "Entretenimiento", icon: "🎮", priority: 10),
            
            // Servicios
            CategoryRule(keyword: "luz del sur", categoryId: "Servicios", icon: "💡", priority: 10),
            CategoryRule(keyword: "enel", categoryId: "Servicios", icon: "💡", priority: 10),
            CategoryRule(keyword: "sedapal", categoryId: "Servicios", icon: "💧", priority: 10),
            CategoryRule(keyword: "claro", categoryId: "Servicios", icon: "📱", priority: 9),
            CategoryRule(keyword: "movistar", categoryId: "Servicios", icon: "📱", priority: 9),
            CategoryRule(keyword: "entel", categoryId: "Servicios", icon: "📱", priority: 9),
            CategoryRule(keyword: "bitel", categoryId: "Servicios", icon: "📱", priority: 9),
            
            // Salud
            CategoryRule(keyword: "inkafarma", categoryId: "Salud", icon: "💊", priority: 9),
            CategoryRule(keyword: "mifarma", categoryId: "Salud", icon: "💊", priority: 9),
            CategoryRule(keyword: "clinica", categoryId: "Salud", icon: "🏥", priority: 8),
            CategoryRule(keyword: "botica", categoryId: "Salud", icon: "💊", priority: 8),
            
            // Ingresos (para categorizar depósitos como ingresos)
            CategoryRule(keyword: "haberes", categoryId: "Ingresos", icon: "💰", priority: 10),
            CategoryRule(keyword: "sueldo", categoryId: "Ingresos", icon: "💰", priority: 10),
            CategoryRule(keyword: "pago de nomina", categoryId: "Ingresos", icon: "💰", priority: 10),
            CategoryRule(keyword: "transferencia recibida", categoryId: "Ingresos", icon: "💵", priority: 5)
        ]
    }
    
    func categorize(description: String, merchantName: String? = nil, originalCategory: String? = nil) -> (category: String, icon: String) {
        let textToSearch = (description + " " + (merchantName ?? "")).lowercased()
        
        // 1. Check rules
        // Sort by priority desc
        let sortedRules = rules.sorted { $0.priority > $1.priority }
        
        for rule in sortedRules {
            if matchRule(rule, text: textToSearch) {
                return (rule.categoryId, rule.icon)
            }
        }
        
        // 2. Fallback to Belvo/Original category if provided and valid
        if let original = originalCategory, !original.isEmpty {
            let mapped = mapBelvoCategory(original)
            return mapped
        }
        
        // 3. Default
        return ("General", "💰")
    }
    
    private func matchRule(_ rule: CategoryRule, text: String) -> Bool {
        switch rule.matchType {
        case .contains:
            return text.contains(rule.keyword.lowercased())
        case .exact:
            return text == rule.keyword.lowercased()
        case .startsWith:
            return text.hasPrefix(rule.keyword.lowercased())
        }
    }
    
    private func mapBelvoCategory(_ category: String) -> (String, String) {
        let lowerCat = category.lowercased()
        
        if lowerCat.contains("transporte") || lowerCat.contains("transport") { return ("Transporte", "🚗") }
        if lowerCat.contains("comida") || lowerCat.contains("food") { return ("Alimentación", "🍔") }
        if lowerCat.contains("bills") || lowerCat.contains("utilities") { return ("Servicios", "💡") }
        if lowerCat.contains("shopping") || lowerCat.contains("compras") { return ("Compras", "🛒") }
        if lowerCat.contains("entertainment") || lowerCat.contains("entretenimiento") { return ("Entretenimiento", "🎬") }
        if lowerCat.contains("health") || lowerCat.contains("salud") { return ("Salud", "💊") }
        
        return ("General", "💰")
    }
}
