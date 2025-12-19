require 'xcodeproj'

project_path = 'ZyraApp.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Encontrar el grupo App
app_group = project.main_group.find_subpath('ZyraApp/App')

# Encontrar el grupo de navegación
nav_group = app_group.find_subpath('Presentation/Views/Navigation', true)

# Encontrar el grupo Core
core_group = project.main_group.find_subpath('ZyraApp/Core', true)
extensions_group = core_group.find_subpath('Extensions', true)

# Agregar los archivos
icons_file = nav_group.new_file('CustomTabBarIcons.swift')
color_hex_file = extensions_group.new_file('Color+Hex.swift')

# Encontrar el target de ZyraApp
target = project.targets.find { |t| t.name == 'ZyraApp' }

# Agregar los archivos al target
target.add_file_references([icons_file, color_hex_file])

# Guardar el proyecto
project.save

puts "Archivos agregados exitosamente al proyecto Xcode"
