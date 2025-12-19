import Foundation
import SwiftUI
import FirebaseFirestore

enum CategoriaType: String, Codable {
    case income = "Ingreso"
    case expense = "Gasto"
}

struct CategoriaModel: Identifiable, Codable {
    var id: String
    let userId: String
    let name: String
    let icon: String
    let color: String
    let type: CategoriaType
    let createdAt: Date
    
    init(id: String = UUID().uuidString,
         userId: String,
         name: String,
         icon: String,
         color: String,
         type: CategoriaType,
         createdAt: Date = Date()) {
        self.id = id
        self.userId = userId
        self.name = name
        self.icon = icon
        self.color = color
        self.type = type
        self.createdAt = createdAt
    }
    
    var colorValue: Color {
        Color(hex: color)
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "userId": userId,
            "name": name,
            "icon": icon,
            "color": color,
            "type": type.rawValue,
            "createdAt": createdAt
        ]
    }
    
    static func fromDictionary(_ dict: [String: Any], id: String) -> CategoriaModel? {
        guard let userId = dict["userId"] as? String,
              let name = dict["name"] as? String,
              let icon = dict["icon"] as? String,
              let color = dict["color"] as? String,
              let typeString = dict["type"] as? String,
              let type = CategoriaType(rawValue: typeString) else {
            return nil
        }
        
        let createdAt: Date
        if let timestamp = dict["createdAt"] as? Timestamp {
            createdAt = timestamp.dateValue()
        } else if let date = dict["createdAt"] as? Date {
            createdAt = date
        } else {
            return nil
        }
        
        return CategoriaModel(
            id: id,
            userId: userId,
            name: name,
            icon: icon,
            color: color,
            type: type,
            createdAt: createdAt
        )
    }
}
