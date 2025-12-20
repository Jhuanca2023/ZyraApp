import Foundation
import FirebaseFirestore

struct Meta: Identifiable, Codable {
    @DocumentID var id: String?
    let userId: String
    var nombre: String
    var montoObjetivo: Double
    var montoActual: Double
    var fechaLimite: Date?
    var estado: EstadoMeta
    var notificado80: Bool = false
    let fechaCreacion: Date
    
    enum EstadoMeta: String, Codable {
        case enProgreso = "en_progreso"
        case completada = "completada"
        case cancelada = "cancelada"
    }
    
    var progreso: Double {
        guard montoObjetivo > 0 else { return 0 }
        return min((montoActual / montoObjetivo) * 100, 100)
    }
    
    var progresoPercentage: Int {
        Int(progreso)
    }
    
    init(id: String? = nil, userId: String, nombre: String, montoObjetivo: Double, montoActual: Double = 0, fechaLimite: Date? = nil, estado: EstadoMeta = .enProgreso, notificado80: Bool = false, fechaCreacion: Date = Date()) {
        self.id = id
        self.userId = userId
        self.nombre = nombre
        self.montoObjetivo = montoObjetivo
        self.montoActual = montoActual
        self.fechaLimite = fechaLimite
        self.estado = estado
        self.notificado80 = notificado80
        self.fechaCreacion = fechaCreacion
    }
}
