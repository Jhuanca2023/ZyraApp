import SwiftUI
import FirebaseAuth

@MainActor
class MovementsViewModel: ObservableObject {
    @Published var movements: [Movement] = []
    @Published var selectedTab: Int = 0
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @Published var filterViewModel = AdvancedFiltersViewModel()
    @Published var exportedFileURL: URL?
    @Published var showShareSheet = false
    @Published var alertMessage: String? // New: For showing validation messages
    
    // Filtro por tarjeta activa (se implementará gestión completa más adelante)
    @AppStorage("activeCardId") private var activeCardId: String = "default"
    
    private let repository = MovementsRepository()
    private let bankingRepository = BankingRepositoryImpl()
    private let notificationsRepository = NotificationsRepository()
    private lazy var fetchTransactionsUseCase = FetchTransactionsUseCase(repository: bankingRepository)
    
    var filteredMovements: [Movement] {
        // 1. Base list
        var result = movements
        
        // 2. Tab filter
        switch selectedTab {
        case 1:
            result = result.filter { $0.type == .expense }
        case 2:
            result = result.filter { $0.type == .income }
        default:
            break
        }
        
        // 3. Advanced Filters
        
        // Date Range
        result = result.filter { $0.date >= filterViewModel.startDate && $0.date <= filterViewModel.endDate }
        
        // Categories
        if !filterViewModel.selectedCategories.isEmpty {
            result = result.filter { filterViewModel.selectedCategories.contains($0.category) }
        }
        
        // Amount Range
        if let min = Double(filterViewModel.minAmount), min > 0 {
            result = result.filter { $0.amount >= min }
        }
        if let max = Double(filterViewModel.maxAmount), max > 0 {
            result = result.filter { $0.amount <= max }
        }
        
        return result
    }
    
    func exportData(format: ExportOptionsView.ExportFormat) {
        let dataToExport = filteredMovements
        
        switch format {
        case .pdf:
            let dateRange = "\(formatDate(filterViewModel.startDate)) - \(formatDate(filterViewModel.endDate))"
            if let url = PDFExportService.shared.generatePDF(movements: dataToExport, dateRange: dateRange) {
                self.exportedFileURL = url
                self.showShareSheet = true
            }
        case .csv:
            if let url = CSVExportService.shared.generateCSV(movements: dataToExport) {
                self.exportedFileURL = url
                self.showShareSheet = true
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: date)
    }
    
    init() {
        loadMovements()
    }
    
    func loadMovements(for cardId: String? = nil) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        Task {
            do {
                // 1. Fetch cards to check connection status
                let cardsRepository = CardsRepository()
                let cards = try await cardsRepository.getCards(userId: userId)
                let disconnectedCardIds = Set(cards.filter { !$0.isConnected }.compactMap { $0.id })
                
                // 2. Fetch manual movements
                let manualMovements = try await repository.fetchMovements(for: userId, cardId: cardId)
                
                // 3. Filter out movements from disconnected cards
                let visibleMovements = manualMovements.filter { !disconnectedCardIds.contains($0.cardId) }
                
                // 4. Sort movements
                let allMovements = visibleMovements.sorted { $0.date > $1.date }
                
                await MainActor.run {
                    self.movements = allMovements
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Error cargando movimientos: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    private func mapToMovement(_ transaction: BankTransaction, userId: String) -> Movement {
        // Use Smart Categorization Service
        let categorization = SmartCategorizationService.shared.categorize(
            description: transaction.description,
            merchantName: transaction.merchant?.merchantName,
            originalCategory: transaction.category
        )
        
        let color = DefaultCategories.expense.first(where: { $0.name == categorization.category })?.color ?? 
                    DefaultCategories.income.first(where: { $0.name == categorization.category })?.color ?? 
                    "#5B259F"
        
        return Movement(
            id: transaction.id,
            userId: userId,
            type: transaction.type == .inflow ? .income : .expense,
            description: transaction.description,
            amount: abs(transaction.amount),
            category: categorization.category,
            categoryIcon: categorization.icon,
            categoryColor: color,
            date: transaction.valueDate,
            cardId: transaction.accountId
        )
    }
    
    func addMovement(
        type: MovementType,
        description: String,
        amount: Double,
        category: String,
        categoryIcon: String,
        categoryColor: String,
        cardId: String
    ) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        Task {
            do {
                // 1. Balance Validation for expenses
                if type == .expense {
                    let cardsRepo = CardsRepository()
                    if let card = try await cardsRepo.getCard(userId: userId, cardId: cardId) {
                        if card.balance < amount {
                            await MainActor.run {
                                self.alertMessage = "Saldo insuficiente en la tarjeta actual."
                            }
                            
                            // Also send a notification for insufficient balance
                            let balanceNotification = NotificationModel(
                                date: Date(),
                                message: "Intento de gasto fallido: Saldo insuficiente en \(card.cardName)",
                                app: "Zyra",
                                type: .retiro,
                                amount: amount,
                                category: category
                            )
                            try? await notificationsRepository.addNotification(userId: userId, notification: balanceNotification)
                            return 
                        }
                    }
                }

                // 2. Add the movement
                let movement = Movement(
                    userId: userId,
                    type: type,
                    description: description,
                    amount: amount,
                    category: category,
                    categoryIcon: categoryIcon,
                    categoryColor: categoryColor,
                    cardId: cardId
                )
                
                try await repository.addMovement(movement)
                
                // 3. Trigger standard notification
                let notification = NotificationModel(
                    date: Date(),
                    message: movement.type == .income ? "¡Recibiste un ingreso!" : "Se registró un nuevo gasto",
                    app: "Zyra",
                    type: movement.type == .income ? .ingreso : .retiro,
                    amount: movement.amount,
                    category: movement.category
                )
                try? await notificationsRepository.addNotification(userId: userId, notification: notification)
                
                // 4. Budget Alert Check (only for expenses)
                if type == .expense {
                    let budgetsVM = BudgetsViewModel()
                    await budgetsVM.loadBudgets()
                    if let progress = budgetsVM.getBudgetProgress(category: category) {
                        if progress.spent >= progress.limit {
                            // Budget exceeded!
                           let budgetNotification = NotificationModel(
                               date: Date(),
                               message: "⚠️ Ahorra más en \(category). Ya cumpliste tu presupuesto.",
                               app: "Zyra",
                               type: .retiro,
                               amount: amount,
                               category: category
                           )
                           try? await notificationsRepository.addNotification(userId: userId, notification: budgetNotification)
                           
                           await MainActor.run {
                               self.alertMessage = "¡Presupuesto alcanzado! Ahorra más en \(category)."
                           }
                        }
                    }
                }
                
                loadMovements()
            } catch {
                await MainActor.run {
                    self.errorMessage = "Error guardando movimiento: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func deleteMovement(_ movement: Movement) {
        Task {
            do {
                try await repository.deleteMovement(movement.id)
                if let index = movements.firstIndex(where: { $0.id == movement.id }) {
                    movements.remove(at: index)
                }
            } catch {
                self.errorMessage = "Error eliminando: \(error.localizedDescription)"
            }
        }
    }
}
