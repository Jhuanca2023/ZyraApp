import Foundation

class SmartCategorizationService {
    static let shared = SmartCategorizationService()
    
    private var rules: [CategoryRule] = []
    private var userRules: [CategoryRule] = []
    private let userRulesStoreKey = "smartCategorization.userRules.v1"
    
    private init() {
        loadDefaultRules()
        loadUserRules()
    }
    
    private func loadDefaultRules() {
        
        rules = [
            CategoryRule(keyword: "uber", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "cabify", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "didi", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "yangango", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "indriver", categoryId: "Transporte", icon: "🚗", priority: 10),
            CategoryRule(keyword: "grifo", categoryId: "Transporte", icon: "⛽️", priority: 8),
            CategoryRule(keyword: "primax", categoryId: "Transporte", icon: "⛽️", priority: 8),
            CategoryRule(keyword: "repsol", categoryId: "Transporte", icon: "⛽️", priority: 8),
            CategoryRule(keyword: "metro", categoryId: "Transporte", icon: "🚇", priority: 6),
            CategoryRule(keyword: "red", categoryId: "Transporte", icon: "🚌", priority: 6),
            
          
            CategoryRule(keyword: "rappi", categoryId: "Alimentación", icon: "🍔", priority: 10),
            CategoryRule(keyword: "pedidosya", categoryId: "Alimentación", icon: "🍔", priority: 10),
            CategoryRule(keyword: "uber eats", categoryId: "Alimentación", icon: "🍔", priority: 10),
            CategoryRule(keyword: "cornershop", categoryId: "Alimentación", icon: "🛒", priority: 9),
            CategoryRule(keyword: "starbucks", categoryId: "Alimentación", icon: "☕️", priority: 9),
            CategoryRule(keyword: "kfc", categoryId: "Alimentación", icon: "🍗", priority: 9),
            CategoryRule(keyword: "mcdonalds", categoryId: "Alimentación", icon: "🍔", priority: 9),
            CategoryRule(keyword: "bembos", categoryId: "Alimentación", icon: "🍔", priority: 9),
            CategoryRule(keyword: "restaurante", categoryId: "Alimentación", icon: "🍽️", priority: 5),
            CategoryRule(keyword: "restaurant", categoryId: "Alimentación", icon: "🍽️", priority: 5),
            
           
            CategoryRule(keyword: "tottus", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "plaza vea", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "metro", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "wong", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "vivanda", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "jumbo", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "lider", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "unimarc", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "santa isabel", categoryId: "Compras", icon: "🛒", priority: 9),
            CategoryRule(keyword: "falabella", categoryId: "Compras", icon: "🛍️", priority: 9),
            CategoryRule(keyword: "ripley", categoryId: "Compras", icon: "🛍️", priority: 9),
            CategoryRule(keyword: "oechsle", categoryId: "Compras", icon: "🛍️", priority: 9),
            CategoryRule(keyword: "zara", categoryId: "Compras", icon: "👗", priority: 9),
            CategoryRule(keyword: "h&m", categoryId: "Compras", icon: "👗", priority: 9),
            CategoryRule(keyword: "sodimac", categoryId: "Compras", icon: "🧰", priority: 8),
            CategoryRule(keyword: "easy", categoryId: "Compras", icon: "🧰", priority: 7),
            
            
            CategoryRule(keyword: "netflix", categoryId: "Entretenimiento", icon: "🎬", priority: 10),
            CategoryRule(keyword: "spotify", categoryId: "Entretenimiento", icon: "🎵", priority: 10),
            CategoryRule(keyword: "cineplanet", categoryId: "Entretenimiento", icon: "🍿", priority: 10),
            CategoryRule(keyword: "cinemark", categoryId: "Entretenimiento", icon: "🍿", priority: 10),
            CategoryRule(keyword: "disney", categoryId: "Entretenimiento", icon: "📺", priority: 10),
            CategoryRule(keyword: "hbo", categoryId: "Entretenimiento", icon: "📺", priority: 10),
            CategoryRule(keyword: "steam", categoryId: "Entretenimiento", icon: "🎮", priority: 10),
            CategoryRule(keyword: "playstation", categoryId: "Entretenimiento", icon: "🎮", priority: 10),
            CategoryRule(keyword: "prime video", categoryId: "Entretenimiento", icon: "🎬", priority: 9),
            
           
            CategoryRule(keyword: "luz del sur", categoryId: "Servicios", icon: "💡", priority: 10),
            CategoryRule(keyword: "enel", categoryId: "Servicios", icon: "💡", priority: 10),
            CategoryRule(keyword: "sedapal", categoryId: "Servicios", icon: "💧", priority: 10),
            CategoryRule(keyword: "aguas andinas", categoryId: "Servicios", icon: "💧", priority: 10),
            CategoryRule(keyword: "chilquinta", categoryId: "Servicios", icon: "💡", priority: 9),
            CategoryRule(keyword: "cge", categoryId: "Servicios", icon: "💡", priority: 9),
            CategoryRule(keyword: "gasco", categoryId: "Servicios", icon: "🔥", priority: 9),
            CategoryRule(keyword: "metrogas", categoryId: "Servicios", icon: "🔥", priority: 9),
            CategoryRule(keyword: "claro", categoryId: "Servicios", icon: "📱", priority: 9),
            CategoryRule(keyword: "movistar", categoryId: "Servicios", icon: "📱", priority: 9),
            CategoryRule(keyword: "entel", categoryId: "Servicios", icon: "📱", priority: 9),
            CategoryRule(keyword: "bitel", categoryId: "Servicios", icon: "📱", priority: 9),
            CategoryRule(keyword: "vtr", categoryId: "Servicios", icon: "📶", priority: 9),
            CategoryRule(keyword: "wom", categoryId: "Servicios", icon: "📱", priority: 9),
            
          
            CategoryRule(keyword: "inkafarma", categoryId: "Salud", icon: "💊", priority: 9),
            CategoryRule(keyword: "mifarma", categoryId: "Salud", icon: "💊", priority: 9),
            CategoryRule(keyword: "clinica", categoryId: "Salud", icon: "🏥", priority: 8),
            CategoryRule(keyword: "botica", categoryId: "Salud", icon: "💊", priority: 8),
            
            CategoryRule(keyword: "haberes", categoryId: "Ingresos", icon: "💰", priority: 10),
            CategoryRule(keyword: "sueldo", categoryId: "Ingresos", icon: "💰", priority: 10),
            CategoryRule(keyword: "pago de nomina", categoryId: "Ingresos", icon: "💰", priority: 10),
            CategoryRule(keyword: "transferencia recibida", categoryId: "Ingresos", icon: "💵", priority: 5),
            CategoryRule(keyword: "abono", categoryId: "Ingresos", icon: "💵", priority: 5),
            CategoryRule(keyword: "deposito", categoryId: "Ingresos", icon: "💵", priority: 5),
            CategoryRule(keyword: "transferencia", categoryId: "Transferencias", icon: "🏦", priority: 7),
            CategoryRule(keyword: "transfer", categoryId: "Transferencias", icon: "🏦", priority: 7),
            CategoryRule(keyword: "webpay", categoryId: "Compras", icon: "💳", priority: 7),
            CategoryRule(keyword: "transbank", categoryId: "Compras", icon: "💳", priority: 7),
            CategoryRule(keyword: "redcompra", categoryId: "Compras", icon: "💳", priority: 7)
        ]
    }

    private func loadUserRules() {
        guard let data = UserDefaults.standard.data(forKey: userRulesStoreKey) else {
            userRules = []
            return
        }

        do {
            userRules = try JSONDecoder().decode([CategoryRule].self, from: data)
        } catch {
            userRules = []
        }
    }

    private func saveUserRules() {
        do {
            let data = try JSONEncoder().encode(userRules)
            UserDefaults.standard.set(data, forKey: userRulesStoreKey)
        } catch {
            return
        }
    }

    func addUserRule(keyword: String, categoryId: String, icon: String, matchType: CategoryMatchType = .contains) {
        let normalizedKeyword = keyword.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedKeyword.isEmpty else { return }

        if let index = userRules.firstIndex(where: { $0.keyword.lowercased() == normalizedKeyword && $0.matchType == matchType }) {
            userRules[index].categoryId = categoryId
            userRules[index].icon = icon
            userRules[index].priority = max(userRules[index].priority, 1000)
        } else {
            var rule = CategoryRule(keyword: normalizedKeyword, categoryId: categoryId, icon: icon, priority: 1000)
            rule.matchType = matchType
            userRules.append(rule)
        }

        saveUserRules()
    }
    
    func categorize(description: String, merchantName: String? = nil, originalCategory: String? = nil) -> (category: String, icon: String) {
        
        if let original = originalCategory, original != "General" && !original.isEmpty {
           
            let ruleIcon = rules.first(where: { $0.categoryId == original })?.icon ?? "💰"
            return (original, ruleIcon)
        }
        
        let textToSearch = (description + " " + (merchantName ?? "")).lowercased()
        
        
        let sortedRules = (userRules + rules).sorted { $0.priority > $1.priority }
        
        for rule in sortedRules {
            if matchRule(rule, text: textToSearch) {
                return (rule.categoryId, rule.icon)
            }
        }
        
       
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
}
