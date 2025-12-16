import SwiftUI

struct BankSelectionView: View {
    @StateObject private var viewModel: BankingViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedInstitution: Institution?
    @State private var showCredentialsSheet = false
    
    init(viewModel: BankingViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var filteredInstitutions: [Institution] {
        if searchText.isEmpty {
            return viewModel.institutions
        }
        return viewModel.institutions.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.zyraBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Buscar banco...", text: $searchText)
                            .textInputAutocapitalization(.never)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(Borders.radiusSmall)
                    .padding()
                    
                    // Banks list
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.5)
                        Spacer()
                    } else if viewModel.institutions.isEmpty {
                        Spacer()
                        VStack(spacing: Spacing.medium) {
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.5))
                            Text("No hay bancos disponibles")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: Spacing.small) {
                                ForEach(filteredInstitutions) { institution in
                                    BankRowView(institution: institution)
                                        .onTapGesture {
                                            selectedInstitution = institution
                                            showCredentialsSheet = true
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("Selecciona tu banco")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showCredentialsSheet) {
            if let institution = selectedInstitution {
                BankCredentialsSheet(
                    institution: institution,
                    viewModel: viewModel,
                    onSuccess: {
                        showCredentialsSheet = false
                        dismiss()
                    }
                )
            }
        }
        .task {
            await viewModel.loadInitialData()
        }
    }
}

// MARK: - Bank Row View
struct BankRowView: View {
    let institution: Institution
    
    var body: some View {
        HStack(spacing: Spacing.medium) {
            // Bank icon/logo
            ZStack {
                Circle()
                    .fill(Color(hex: institution.primaryColor ?? "#4A6CF7"))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "building.columns.fill")
                    .font(.title3)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(institution.name)
                    .font(.body.weight(.medium))
                
                if institution.status != .healthy {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption2)
                        Text(institution.status == .down ? "No disponible" : "En mantenimiento")
                            .font(.caption)
                    }
                    .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Borders.radiusSmall)
        .opacity(institution.isAvailable ? 1.0 : 0.6)
    }
}

// MARK: - Bank Credentials Sheet
struct BankCredentialsSheet: View {
    let institution: Institution
    @ObservedObject var viewModel: BankingViewModel
    let onSuccess: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var credentials: [String: String] = [:]
    @State private var isConnecting = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.zyraBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Spacing.large) {
                        // Bank header
                        VStack(spacing: Spacing.small) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: institution.primaryColor ?? "#4A6CF7"))
                                    .frame(width: 80, height: 80)
                                
                                Image(systemName: "building.columns.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.white)
                            }
                            
                            Text(institution.name)
                                .font(.title2.weight(.semibold))
                            
                            Text("Ingresa tus credenciales de banca en línea")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top)
                        
                        // Credentials form
                        VStack(spacing: Spacing.medium) {
                            if let formFields = institution.formFields {
                                ForEach(formFields, id: \.name) { field in
                                    TextFieldView(
                                        title: field.label,
                                        placeholder: field.placeholder ?? field.label,
                                        text: Binding(
                                            get: { credentials[field.name] ?? "" },
                                            set: { credentials[field.name] = $0 }
                                        ),
                                        isSecure: field.type == "password",
                                        keyboardType: field.type == "text" && field.name.contains("number") ? .numberPad : .default
                                    )
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        // Security notice
                        HStack(spacing: Spacing.small) {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(AppColors.purpleButton)
                            Text("Tus credenciales están protegidas y encriptadas")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(Borders.radiusSmall)
                        .padding(.horizontal)
                        
                        // Connect button
                        PrimaryButton(
                            title: "Conectar banco",
                            icon: "link",
                            isEnabled: !credentials.isEmpty,
                            isLoading: isConnecting,
                            useGradient: true
                        ) {
                            Task {
                                await connectBank()
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, Spacing.large)
                }
            }
            .navigationTitle("Credenciales")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func connectBank() async {
        isConnecting = true
        let success = await viewModel.connectBank(
            institution: institution.code,
            credentials: credentials
        )
        isConnecting = false
        
        if success {
            onSuccess()
        }
    }
}
