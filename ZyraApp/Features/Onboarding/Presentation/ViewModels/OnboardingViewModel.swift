import SwiftUI
import Combine

class OnboardingViewModel: ObservableObject {
    @Published var currentPage = 0
    @Published var slides: [OnboardingSlide] = OnboardingSlide.slides
    
    var totalSlides: Int {
        slides.count
    }
    
    var isLastSlide: Bool {
        currentPage == slides.count - 1
    }
    
    func next() {
        if currentPage < slides.count - 1 {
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
