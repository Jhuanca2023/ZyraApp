import SwiftUI
import PDFKit
import UIKit
import FirebaseAuth

class PDFExportService {
    static let shared = PDFExportService()
    private let notificationsRepository = NotificationsRepository()
    
    private init() {}
    
    func generatePDF(movements: [Movement], dateRange: String) -> URL? {
        guard let userId = Auth.auth().currentUser?.uid else { return nil }
        // 1. Setup page (A4)
        let pageWidth: CGFloat = 595.2
        let pageHeight: CGFloat = 841.8
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        
        let pdfData = renderer.pdfData { context in
            context.beginPage()
            
            // 2. Header
            drawHeader(context: context.cgContext, pageRect: pageRect, dateRange: dateRange)
            
            // 3. Totals
            let income = movements.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
            let expenses = movements.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
            drawTotals(income: income, expenses: expenses, pageRect: pageRect)
            
            // 4. Table Header
            drawTableHeader(pageRect: pageRect, yPosition: 200)
            
            // 5. Rows
            drawRows(movements: movements, context: context, pageRect: pageRect)
        }
        
        // 6. Save to temp file
        let fileName = "Reporte_Zyra_\(Date().timeIntervalSince1970).pdf"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            try pdfData.write(to: tempURL)
            
            // Trigger notification
            Task {
                let notification = NotificationModel(
                    date: Date(),
                    message: "Tu reporte PDF ha sido generado con éxito.",
                    app: "Zyra",
                    type: .exportacion,
                    amount: nil,
                    category: "Reporte"
                )
                try? await notificationsRepository.addNotification(userId: userId, notification: notification)
            }
            
            return tempURL
        } catch {
            print("Error saving PDF: \(error)")
            return nil
        }
    }
    
    private func drawHeader(context: CGContext, pageRect: CGRect, dateRange: String) {
        let title = "Reporte Financiero - Zyra"
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
            .foregroundColor: UIColor(named: "PrimaryColor") ?? UIColor.black
        ]
        
        title.draw(at: CGPoint(x: 40, y: 40), withAttributes: attributes)
        
        let subtitle = "Periodo: \(dateRange)"
        let subAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.gray
        ]
        
        subtitle.draw(at: CGPoint(x: 40, y: 75), withAttributes: subAttributes)
    }
    
    private func drawTotals(income: Double, expenses: Double, pageRect: CGRect) {
        let yPos: CGFloat = 110
        let boxWidth: CGFloat = (pageRect.width - 100) / 2
        
        // Income Box
        let incomeString = "Ingresos: S/ \(String(format: "%.2f", income))"
        let incomeAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 16, weight: .semibold),
            .foregroundColor: UIColor.systemGreen
        ]
        incomeString.draw(at: CGPoint(x: 40, y: yPos), withAttributes: incomeAttrs)
        
        // Expense Box
        let expenseString = "Gastos: S/ \(String(format: "%.2f", expenses))"
        let expenseAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 16, weight: .semibold),
            .foregroundColor: UIColor.systemRed
        ]
        expenseString.draw(at: CGPoint(x: 40 + boxWidth + 20, y: yPos), withAttributes: expenseAttrs)
    }
    
    private func drawTableHeader(pageRect: CGRect, yPosition: CGFloat) {
        let columns = ["Fecha", "Concepto", "Categoría", "Monto"]
        let xPositions: [CGFloat] = [40, 120, 350, 480]
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .bold),
            .foregroundColor: UIColor.black
        ]
        
        for (index, col) in columns.enumerated() {
            col.draw(at: CGPoint(x: xPositions[index], y: yPosition), withAttributes: attributes)
        }
        
        // Line
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 40, y: yPosition + 20))
        path.addLine(to: CGPoint(x: pageRect.width - 40, y: yPosition + 20))
        UIColor.lightGray.setStroke()
        path.lineWidth = 1
        path.stroke()
    }
    
    private func drawRows(movements: [Movement], context: UIGraphicsPDFRendererContext, pageRect: CGRect) {
        var yPosition: CGFloat = 230
        let xPositions: [CGFloat] = [40, 120, 350, 480]
        let rowHeight: CGFloat = 30
        
        let dateParams: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.darkGray]
        let textParams: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.black]
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yy"
        
        for movement in movements.prefix(500) { // Limit for simplicity in this version
            if yPosition > pageRect.height - 50 {
                context.beginPage()
                yPosition = 50
                // Redraw header for new page if needed (skipped for simplicity)
            }
            
            // Date
            let dateStr = dateFormatter.string(from: movement.date)
            dateStr.draw(at: CGPoint(x: xPositions[0], y: yPosition), withAttributes: dateParams)
            
            // Description (Truncated)
            var desc = movement.description
            if desc.count > 35 { desc = String(desc.prefix(32)) + "..." }
            desc.draw(at: CGPoint(x: xPositions[1], y: yPosition), withAttributes: textParams)
            
            // Category
            movement.category.draw(at: CGPoint(x: xPositions[2], y: yPosition), withAttributes: textParams)
            
            // Amount
            let amountStr = "S/ \(String(format: "%.2f", movement.amount))"
            let color = movement.type == .income ? UIColor.systemGreen : UIColor.black
            let amountParams: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10, weight: .medium), .foregroundColor: color]
            
            amountStr.draw(at: CGPoint(x: xPositions[3], y: yPosition), withAttributes: amountParams)
            
            yPosition += rowHeight
        }
    }
}
