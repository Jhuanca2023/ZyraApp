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
    @Published var alertMessage: String?
    @Published var transactionSuccess = false
    
   
    @AppStorage("activeCardId") private var activeCardId: String = "default"
    
    private let repository = MovementsRepository()
    private let categoriesRepository = CategoriesRepository()
    private let bankingRepository = BankingRepositoryImpl()
    private let notificationsRepository = NotificationsRepository()
    private lazy var fetchTransactionsUseCase = FetchTransactionsUseCase(repository: bankingRepository)

    @Published var categories: [CategoriaModel] = []
    
    var filteredMovements: [Movement] {
       
        var result = movements
        
       
        switch selectedTab {
        case 1:
            result = result.filter { $0.type == .expense }
        case 2:
            result = result.filter { $0.type == .income }
        default:
            break
        }
        
      
        result = result.filter { $0.date >= filterViewModel.startDate && $0.date <= filterViewModel.endDate }
        
       
        if !filterViewModel.selectedCategories.isEmpty {
            result = result.filter { filterViewModel.selectedCategories.contains($0.category) }
        }
        
       
        if let min = Double(filterViewModel.minAmount), min > 0 {
            result = result.filter { $0.amount >= min }
        }
        if let max = Double(filterViewModel.maxAmount), max > 0 {
            result = result.filter { $0.amount <= max }
        }

        return result.sorted {
            if $0.category == $1.category {
                return $0.date > $1.date
            }
            return $0.category.localizedCaseInsensitiveCompare($1.category) == .orderedAscending
        }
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
        loadCategories()
    }

    func loadCategories() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        Task {
            do {
                let fetched = try await categoriesRepository.fetchCategories(for: userId)
                await MainActor.run {
                    self.categories = fetched
                }
            } catch {
                await MainActor.run {
                    self.categories = DefaultCategories.createDefault(for: userId)
                }
            }
        }
    }

    func updateCategory(for movement: Movement, to category: CategoriaModel) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        if movement.id.hasPrefix("fintoc_") {
            SmartCategorizationService.shared.addUserRule(
                keyword: movement.description,
                categoryId: category.name,
                icon: category.icon,
                matchType: .exact
            )

            await MainActor.run {
                if let index = self.movements.firstIndex(where: { $0.id == movement.id }) {
                    let updated = Movement(
                        id: movement.id,
                        userId: movement.userId,
                        type: movement.type,
                        description: movement.description,
                        amount: movement.amount,
                        category: category.name,
                        categoryIcon: category.icon,
                        categoryColor: category.color,
                        date: movement.date,
                        cardId: movement.cardId
                    )
                    self.movements[index] = updated
                }
            }

            loadMovements()
            return
        }

        do {
            try await repository.updateMovementCategory(
                movementId: movement.id,
                category: category.name,
                categoryIcon: category.icon,
                categoryColor: category.color
            )

            await MainActor.run {
                if let index = self.movements.firstIndex(where: { $0.id == movement.id }) {
                    let updated = Movement(
                        id: movement.id,
                        userId: userId,
                        type: movement.type,
                        description: movement.description,
                        amount: movement.amount,
                        category: category.name,
                        categoryIcon: category.icon,
                        categoryColor: category.color,
                        date: movement.date,
                        cardId: movement.cardId
                    )
                    self.movements[index] = updated
                }
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Error actualizando categoría: \(error.localizedDescription)"
            }
        }
    }
    
    func loadMovements(for cardId: String? = nil) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        Task {
            do {
                
                let cardsRepository = CardsRepository()
                let cards = try await cardsRepository.getCards(userId: userId)
                let disconnectedCardIds = Set(cards.filter { !$0.isConnected }.compactMap { $0.id })
                
                
                let manualMovements = try await repository.fetchMovements(for: userId, cardId: cardId)

                let bankMovements: [Movement]
                do {
                    let bankTransactions = try await fetchTransactionsUseCase.getAllTransactions(
                        dateFrom: filterViewModel.startDate,
                        dateTo: filterViewModel.endDate
                    )
                    bankMovements = bankTransactions.map { self.mapToMovement($0, userId: userId) }
                } catch {
                    bankMovements = []
                }
                
               
                let visibleMovements = manualMovements.filter { !disconnectedCardIds.contains($0.cardId) }
                
               
                let allMovements = (visibleMovements + bankMovements).sorted { $0.date > $1.date }
                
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
               
                if type == .expense {
                    let cardsRepo = CardsRepository()
                    if let card = try await cardsRepo.getCard(userId: userId, cardId: cardId) {
                        if card.balance < amount {
                            await MainActor.run {
                                self.alertMessage = "Saldo insuficiente en la tarjeta actual."
                            }
                            return 
                        }
                    }
                }

               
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
                
                
                let notification = NotificationModel(
                    date: Date(),
                    message: movement.type == .income ? "¡Recibiste un ingreso!" : "Se registró un nuevo gasto",
                    app: "Zyra",
                    type: movement.type == .income ? .ingreso : .retiro,
                    amount: movement.amount,
                    category: movement.category
                )
                try? await notificationsRepository.addNotification(userId: userId, notification: notification)
                
               
                if type == .expense {
                    let budgetsVM = BudgetsViewModel()
                    await budgetsVM.loadBudgets()
                    if let progress = budgetsVM.getBudgetProgress(category: category) {
                        if progress.spent >= progress.limit {
                          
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
                
              
                await MainActor.run {
                    self.transactionSuccess = true
                }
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
