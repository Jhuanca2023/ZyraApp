import SwiftUI
import Combine

class OnboardingViewModel: ObservableObject {
    @Published var currentPage = 0
    
    var totalSlides: Int {
        3
    }
    
    var isLastSlide: Bool {
        currentPage == totalSlides - 1
    }
    
    func next() {
        if currentPage < totalSlides - 1 {
            withAnimation {
                currentPage += 1
            }
        }
    }
    
    func previous() {
        if currentPage > 0 {
            withAnimation {
                currentPage -= 1
            }
        }
    }
    
    func skipToLogin() {
    }
}
