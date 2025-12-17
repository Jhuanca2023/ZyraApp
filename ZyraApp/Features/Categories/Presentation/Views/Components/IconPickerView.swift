import SwiftUI

struct IconPickerView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedIcon: String
    @State private var searchText = ""
    @State private var selectedCategory = "Finanzas"
    
    let iconCategories: [String: [String]] = [
        "Finanzas": [
            "dollarsign.circle.fill", "banknote.fill", "creditcard.fill",
            "chart.line.uptrend.xyaxis", "chart.bar.fill", "percent",
            "cart.fill", "bag.fill", "giftcard.fill"
        ],
        "Transporte": [
            "car.fill", "bus.fill", "bicycle", "airplane",
            "tram.fill", "ferry.fill", "fuelpump.fill",
            "parkingsign.circle.fill", "figure.walk"
        ],
        "Comida": [
            "fork.knife", "cup.and.saucer.fill", "wineglass.fill",
            "birthday.cake.fill", "carrot.fill", "leaf.fill",
            "takeoutbag.and.cup.and.straw.fill", "popcorn.fill"
        ],
        "Hogar": [
            "house.fill", "light.beacon.max.fill", "fan.fill",
            "sofa.fill", "bed.double.fill", "shower.fill",
            "toilet.fill", "lamp.desk.fill", "cabinet.fill"
        ],
        "Entretenimiento": [
            "gamecontroller.fill", "tv.fill", "music.note",
            "film.fill", "headphones", "book.fill",
            "theatermasks.fill", "sportscourt.fill", "tennisball.fill"
        ],
        "Salud": [
            "heart.fill", "cross.case.fill", "pill.fill",
            "lungs.fill", "figure.run", "bed.double.circle.fill",
            "waveform.path.ecg", "cross.vial.fill"
        ],
        "Educación": [
            "book.fill", "graduationcap.fill", "pencil",
            "backpack.fill", "note.text", "calendar",
            "brain.head.profile", "studentdesk"
        ],
        "Ropa": [
            "tshirt.fill", "shoe.fill", "eyeglasses",
            "handbag.fill", "watch.analog", "crown.fill"
        ],
        "Tecnología": [
            "iphone", "laptopcomputer", "applewatch",
            "headphones", "airpodspro", "tv.fill",
            "printer.fill", "wifi", "antenna.radiowaves.left.and.right"
        ],
        "Otros": [
            "star.fill", "flame.fill", "bolt.fill",
            "gift.fill", "tag.fill", "paperplane.fill",
            "bell.fill", "trash.fill", "folder.fill"
        ]
    ]
    
    var filteredIcons: [String] {
        let categoryIcons = iconCategories[selectedCategory] ?? []
        if searchText.isEmpty {
            return categoryIcons
        }
        return categoryIcons.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                TextField("Buscar icono...", text: $searchText)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding()
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(iconCategories.keys.sorted()), id: \.self) { category in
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
                }
                .padding(.bottom, 10)
                
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 20) {
                        ForEach(filteredIcons, id: \.self) { icon in
                            Button(action: {
                                selectedIcon = icon
                                dismiss()
                            }) {
                                VStack(spacing: 8) {
                                    Image(systemName: icon)
                                        .font(.system(size: 30))
                                        .foregroundColor(selectedIcon == icon ? .white : Color(hex: "#5B259F"))
                                        .frame(width: 60, height: 60)
                                        .background(
                                            Circle()
                                                .fill(selectedIcon == icon ? Color(hex: "#5B259F") : Color(.systemGray6))
                                        )
                                        .overlay(
                                            Circle()
                                                .stroke(selectedIcon == icon ? Color(hex: "#5B259F") : Color.clear, lineWidth: 2)
                                        )
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Seleccionar Icono")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Listo") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#5B259F"))
                }
            }
        }
    }
}

#Preview {
    IconPickerView(selectedIcon: .constant("cart.fill"))
}
