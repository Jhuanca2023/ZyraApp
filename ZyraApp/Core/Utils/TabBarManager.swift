import SwiftUI

class TabBarManager: ObservableObject {
    @Published var isVisible: Bool = true
    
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
