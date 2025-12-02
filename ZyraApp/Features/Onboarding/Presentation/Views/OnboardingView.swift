import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            GeometryReader { geo in
                ZStack {
                    TabView(selection: $viewModel.currentPage) {
                        ForEach(Array(viewModel.slides.enumerated()), id: \.offset) { (index, slide) in
                            SlideView(slide: slide)
                                .tag(index)
                                .frame(width: geo.size.width, height: geo.size.height)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    
                    VStack {
                        Spacer()
                        
                        HStack(spacing: 12) {
                            ForEach(0..<viewModel.totalSlides, id: \.self) { i in
                                Capsule()
                                    .fill(i == viewModel.currentPage ? Color.white : Color.white.opacity(0.5))
                                    .frame(width: i == viewModel.currentPage ? 24 : 8, height: 8)
                                    .animation(.spring(), value: viewModel.currentPage)
                            }
                        }
                        .padding(.bottom, 16)
                        
                        if viewModel.isLastSlide {
                            Button(action: {
                                withAnimation {
                                    authCoordinator.skipOnboarding()
                                }
                            }) {
                                Text("Comenzar")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .frame(maxWidth: .infinity)
                            }
                            .background(Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white, lineWidth: 1)
                            )
                            .padding(.horizontal, 24)
                            .padding(.bottom, 40)
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .ignoresSafeArea()
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AuthCoordinator())
}
