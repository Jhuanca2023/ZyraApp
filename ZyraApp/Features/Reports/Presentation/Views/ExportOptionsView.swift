import SwiftUI

struct ExportOptionsView: View {
    @Binding var isPresented: Bool
    var onExport: (ExportFormat) -> Void
    @StateObject private var subscriptionViewModel = SubscriptionViewModel()
    @State private var showPremiumView = false
    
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
                    if subscriptionViewModel.canExportPDF() {
                        onExport(.pdf)
                        isPresented = false
                    } else {
                        showPremiumView = true
                    }
                }) {
                    VStack {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.red)
                            
                            if !subscriptionViewModel.canExportPDF() {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.yellow)
                                    .offset(x: 5, y: -5)
                            }
                        }
                        Text("PDF")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        if !subscriptionViewModel.canExportPDF() {
                            Text("Premium")
                                .font(.caption2)
                                .foregroundColor(.yellow)
                        }
                    }
                    .frame(width: 100, height: 100)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(subscriptionViewModel.canExportPDF() ? Color.clear : Color.yellow, lineWidth: 2)
                    )
                }
                
                Button(action: {
                    if subscriptionViewModel.canExportExcel() {
                        onExport(.csv)
                        isPresented = false
                    } else {
                        showPremiumView = true
                    }
                }) {
                    VStack {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "tablecells.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.green)
                            
                            if !subscriptionViewModel.canExportExcel() {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.yellow)
                                    .offset(x: 5, y: -5)
                            }
                        }
                        
                        Text("Excel / CSV")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        if !subscriptionViewModel.canExportExcel() {
                            Text("Premium")
                                .font(.caption2)
                                .foregroundColor(.yellow)
                        }
                    }
                    .frame(width: 100, height: 100)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(subscriptionViewModel.canExportExcel() ? Color.clear : Color.yellow, lineWidth: 2)
                    )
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
        .task {
            await subscriptionViewModel.fetchSubscription()
        }
        .sheet(isPresented: $showPremiumView) {
            PremiumView()
        }
    }
}
