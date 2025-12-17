require 'xcodeproj'

project_path = 'ZyraApp.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find main group
main_group = project.main_group.find_subpath('ZyraApp')

# Create Banking module structure
features_group = main_group.find_subpath('Features', true)
banking_group = features_group.new_group('Banking')

# Domain layer
domain_group = banking_group.new_group('Domain')
entities_group = domain_group.new_group('Entities')
use_cases_group = domain_group.new_group('UseCases')
repositories_group = domain_group.new_group('Repositories')

# Data layer
data_group = banking_group.new_group('Data')
services_group = data_group.new_group('Services')
data_repos_group = data_group.new_group('Repositories')
config_group = data_group.new_group('Config')

# Presentation layer
presentation_group = banking_group.new_group('Presentation')
viewmodels_group = presentation_group.new_group('ViewModels')
views_group = presentation_group.new_group('Views')
components_group = views_group.new_group('Components')

# Add entity files
entity_files = ['BankAccount.swift', 'BankTransaction.swift', 'BankLink.swift', 'Institution.swift']
entity_files.each do |file|
  file_ref = entities_group.new_file("ZyraApp/Features/Banking/Domain/Entities/#{file}")
  project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([file_ref])
end

# Add use case files
usecase_files = ['ConnectBankUseCase.swift', 'FetchAccountsUseCase.swift', 'FetchTransactionsUseCase.swift']
usecase_files.each do |file|
  file_ref = use_cases_group.new_file("ZyraApp/Features/Banking/Domain/UseCases/#{file}")
  project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([file_ref])
end

# Add repository protocol
repo_file = repositories_group.new_file('ZyraApp/Features/Banking/Domain/Repositories/BankingRepository.swift')
project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([repo_file])

# Add service files
service_file = services_group.new_file('ZyraApp/Features/Banking/Data/Services/BelvoAPIService.swift')
project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([service_file])

# Add repository implementation
repo_impl_file = data_repos_group.new_file('ZyraApp/Features/Banking/Data/Repositories/BankingRepositoryImpl.swift')
project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([repo_impl_file])

# Add config file
config_file = config_group.new_file('ZyraApp/Features/Banking/Data/Config/BelvoConfig.swift')
project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([config_file])

# Add ViewModel
viewmodel_file = viewmodels_group.new_file('ZyraApp/Features/Banking/Presentation/ViewModels/BankingViewModel.swift')
project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([viewmodel_file])

# Add View files
view_files = ['BankSelectionView.swift', 'ConnectedBanksView.swift', 'BankAccountsListView.swift']
view_files.each do |file|
  file_ref = views_group.new_file("ZyraApp/Features/Banking/Presentation/Views/#{file}")
  project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([file_ref])
end

# Add component files
component_file = components_group.new_file('ZyraApp/Features/Banking/Presentation/Views/Components/BankAccountCardView.swift')
project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([component_file])

# Add DesignConstants.swift to UI/Theme
ui_group = main_group.find_subpath('UI', true)
theme_group = ui_group.find_subpath('Theme', true)
design_constants_file = theme_group.new_file('ZyraApp/UI/Theme/DesignConstants.swift')
project.targets.find { |t| t.name == 'ZyraApp' }.add_file_references([design_constants_file])

# Save project
project.save

puts "✅ Todos los archivos de Banking agregados exitosamente al proyecto Xcode"
puts "📦 Total de archivos agregados: #{entity_files.count + usecase_files.count + view_files.count + 7}"
