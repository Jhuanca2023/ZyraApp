import SwiftUI

struct MetasView: View {
    @StateObject private var viewModel = MetasViewModel()
    @EnvironmentObject var tabBarManager: TabBarManager
    @State private var showCrearMeta = false
    @State private var showAgregarAporte = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Metas")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .opacity(0)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 10)
                .background(Color(.systemGray6))
                
                if viewModel.isLoading && viewModel.metas.isEmpty {
                    VStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                } else if viewModel.metas.isEmpty {
                    // Empty State
                    VStack {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "target")
                                .font(.system(size: 50))
                                .foregroundColor(.gray.opacity(0.3))
                            
                            Text("No tienes metas de ahorro")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.gray)
                            
                            Text("Crea tu primera meta para comenzar a ahorrar")
                                .font(.system(size: 14))
                                .foregroundColor(.gray.opacity(0.6))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, 40)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    List {
                        // Metas en Progreso
                        if !viewModel.metasEnProgreso.isEmpty {
                            Section(header: Text("En Progreso")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.gray)
                                .textCase(nil)
                            ) {
                                ForEach(viewModel.metasEnProgreso) { meta in
                                    NavigationLink(destination: DetalleMetaView(meta: meta, viewModel: viewModel)) {
                                        MetaItemView(meta: meta)
                                    }
                                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            viewModel.deleteMeta(meta.id ?? "")
                                        } label: {
                                            Label("Eliminar", systemImage: "trash")
                                        }
                                        .tint(.red)
                                    }
                                }
                            }
                        }
                        
                        // Metas Completadas
                        if !viewModel.metasCompletadas.isEmpty {
                            Section(header: Text("Completadas")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.gray)
                                .textCase(nil)
                            ) {
                                ForEach(viewModel.metasCompletadas) { meta in
                                    NavigationLink(destination: DetalleMetaView(meta: meta, viewModel: viewModel)) {
                                        MetaItemView(meta: meta)
                                    }
                                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            viewModel.deleteMeta(meta.id ?? "")
                                        } label: {
                                            Label("Eliminar", systemImage: "trash")
                                        }
                                        .tint(.red)
                                    }
                                }
                            }
                        }
                        
                        // Bottom padding for List
                        Color.clear
                            .frame(height: 80)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .refreshable {
                        viewModel.fetchMetas()
                    }
                }
            }
            .background(Color(.systemGray6))
            
            // Floating Action Button
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    Menu {
                        Button(action: {
                            showCrearMeta = true
                        }) {
                            Label("Crear Meta", systemImage: "target")
                        }
                        
                        Button(action: {
                            showAgregarAporte = true
                        }) {
                            Label("Agregar Aporte", systemImage: "plus.circle.fill")
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "#5B259F"),
                                            Color(hex: "#7B3FC9")
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 60, height: 60)
                                .shadow(
                                    color: Color(hex: "#5B259F").opacity(0.4),
                                    radius: 12,
                                    x: 0,
                                    y: 6
                                )
                            
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showCrearMeta) {
            CrearMetaView(viewModel: viewModel)
        }
        .sheet(isPresented: $showAgregarAporte) {
            AgregarAporteView(viewModel: viewModel)
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage)
        }
        .onAppear {
            tabBarManager.hide()
            viewModel.fetchMetas()
        }
    }
}

#Preview {
    NavigationStack {
        MetasView()
            .environmentObject(TabBarManager())
    }
}
