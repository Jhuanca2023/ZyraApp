
import SwiftUI

struct EmojiPickerView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedEmoji: String
    @State private var searchText = ""
    @State private var selectedCategory = "General"
    
    // Categorias de Emojis
    let emojiCategories: [String: [String]] = [
        "General": ["🍔", "🚗", "🎬", "🏠", "🛒", "💰", "🎁", "💊", "📚", "👕", "💻", "⭐"],
        "Finanzas": ["💰", "💸", "💳", "🧾", "📉", "📈", "🏦", "💎", "🪙"],
        "Comida": ["🍔", "🍕", "🥗", "🍣", "🍦", "🍩", "☕", "🍺", "🍷", "🍎", "🥑", "🍓"],
        "Transporte": ["🚗", "🚕", "🚌", "✈️", "🚀", "🚲", "🛵", "🛴", "⛽", "🚧"],
        "Hogar": ["🏠", "🛏️", "🚿", "🛋️", "🧹", "🧺", "🪴", "💡", "🔑", "📦"],
        "Entretenimiento": ["🎬", "🎮", "🎧", "🎨", "🎭", "🎫", "🎲", "🎯", "⚽", "🏀"],
        "Salud": ["💊", "🩺", "🩹", "🩸", "🏋️", "🧘", "🥗", "🦷", "🏥"],
        "Educación": ["📚", "✏️", "🎓", "🎒", "🔬", "🔭", "📝", "🏫"],
        "Ropa": ["👕", "👗", "👟", "👠", "🧢", "🕶️", "💍", "👜"],
        "Tecnología": ["💻", "📱", "📷", "⌚", "⌨️", "🖱️", "🔋", "🔌"],
        "Naturaleza": ["🌲", "🌻", "🐶", "🐱", "🐾", "🌹", "🌵", "🌴", "☀️", "🌙"]
    ]
    
    var filteredEmojis: [String] {
        let categoryEmojis = emojiCategories[selectedCategory] ?? []
        // Simple search logic if needed, but emojis don't respond well to text search without mapping
        // For simplicity, search could filter by category name or just return the current category
        // A more advanced implementations would map keywords to emojis.
        // For now, if searchText is not empty, we could show all categories flattened or simple keyword match if we had descriptions.
        // We will stick to Category filtering for this iteration to keep it robust.
        return categoryEmojis
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // Category Selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(emojiCategories.keys.sorted()), id: \.self) { category in
                            Button(action: {
                                selectedCategory = category
                            }) {
                                Text(category)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(selectedCategory == category ? .white : .black)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedCategory == category ? Color(hex: "#5B259F") : Color(.systemGray5))
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 20) {
                        ForEach(filteredEmojis, id: \.self) { emoji in
                            Button(action: {
                                selectedEmoji = emoji
                                dismiss()
                            }) {
                                Text(emoji)
                                    .font(.system(size: 40))
                                    .frame(width: 60, height: 60)
                                    .background(
                                        Circle()
                                            .fill(selectedEmoji == emoji ? Color(hex: "#5B259F").opacity(0.1) : Color.clear)
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(selectedEmoji == emoji ? Color(hex: "#5B259F") : Color.clear, lineWidth: 2)
                                    )
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Seleccionar Emoji")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#5B259F"))
                }
            }
        }
    }
}

#Preview {
    EmojiPickerView(selectedEmoji: .constant("🍔"))
}
