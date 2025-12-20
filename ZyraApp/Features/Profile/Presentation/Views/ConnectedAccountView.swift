import SwiftUI

struct ConnectedAccountView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    Text("Bancos Conectados")
                        .font(.headline)
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    // Invisible spacer for alignment
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.clear)
                }
                .padding()
                .background(Color.white)
                
                if viewModel.connectedBanks.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        Text("No tienes bancos conectados")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                } else {
                    List(viewModel.connectedBanks) { bank in
                        bankRow(bank: bank)
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private func bankRow(bank: ConnectedBank) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(bank.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                Text(bank.accountNumber)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Group {
                if bank.isConnected {
                    Button(action: {
                        viewModel.disconnectBank(id: bank.id)
                    }) {
                        Text("Desconectar")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.red)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                } else {
                    Button(action: {
                        viewModel.connectBank(id: bank.id)
                    }) {
                        Text("Conectar")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.blue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
    }
}
