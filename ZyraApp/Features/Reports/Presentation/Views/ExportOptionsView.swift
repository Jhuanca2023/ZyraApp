import SwiftUI

struct ExportOptionsView: View {
    @Binding var isPresented: Bool
    var onExport: (ExportFormat) -> Void
    
    enum ExportFormat {
        case pdf
        case csv
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 10)
            
            Text("Exportar Movimientos")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Selecciona el formato para descargar tu reporte.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            HStack(spacing: 20) {
                Button(action: {
                    onExport(.pdf)
                    isPresented = false
                }) {
                    VStack {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.red)
                        Text("PDF")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                    .frame(width: 100, height: 100)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(15)
                }
                
                Button(action: {
                    onExport(.csv)
                    isPresented = false
                }) {
                    VStack {
                        Image(systemName: "tablecells.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.green)
                        Text("Excel / CSV")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                    .frame(width: 100, height: 100)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(15)
                }
            }
            .padding(.top, 10)
            
            Button("Cancelar") {
                isPresented = false
            }
            .foregroundColor(.gray)
            .padding(.bottom, 20)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
    }
}
