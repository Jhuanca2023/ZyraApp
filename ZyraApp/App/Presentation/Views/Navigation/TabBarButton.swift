import SwiftUI

struct TabBarButton: View {
    let icon: String
    let index: Int
    @Binding var selectedTab: Int
    
    var body: some View {
        Button {
            selectedTab = index
        } label: {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(selectedTab == index ? Color("ComplementaryColor") : .gray)
                .padding(15)
        }
    }
}
