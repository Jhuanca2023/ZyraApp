import Foundation

class CSVExportService {
    static let shared = CSVExportService()
    
    private init() {}
    
    func generateCSV(movements: [Movement]) -> URL? {
        var csvString = "Fecha,Concepto,Categoría,Tipo,Monto\n"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        
        for movement in movements {
            let date = dateFormatter.string(from: movement.date)
            let desc = movement.description.replacingOccurrences(of: ",", with: " ") // Avoid CSV breaking
            let category = movement.category
            let type = movement.type == .income ? "Ingreso" : "Gasto"
            let amount = String(format: "%.2f", movement.amount)
            
            let row = "\(date),\(desc),\(category),\(type),\(amount)\n"
            csvString.append(row)
        }
        
        let fileName = "Zyra_Export_\(Date().timeIntervalSince1970).csv"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            try csvString.write(to: tempURL, atomically: true, encoding: .utf8)
            return tempURL
        } catch {
            print("Error creating CSV: \(error)")
            return nil
        }
    }
}
