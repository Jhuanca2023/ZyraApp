import SwiftUI

class TabBarManager: ObservableObject {
    @Published var isVisible: Bool = true
    @Published var selectedTab: Int = 0
    
    func show() {
        withAnimation {
            isVisible = true
        }
    }
    
    func hide() {
        withAnimation {
            isVisible = false
        }
    }
}
