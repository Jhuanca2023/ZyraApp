import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    @State private var currentPage = 0
    
    
    private let backgroundGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(hex: "#5B259F"),
            Color(hex: "#D71CDB").opacity(0.71)
        ]),
        startPoint: .top,
        endPoint: .bottom
    )
    
    var body: some View {
        ZStack {
            
            backgroundGradient
                .ignoresSafeArea()
            
            GeometryReader { geo in
                TabView(selection: $currentPage) {
                    
                    
                    VStack(spacing: 0) {
                        ZStack(alignment: .top) {
                            Image("home1")
                                .resizable()
                                .scaledToFit()
                                .frame(width: geo.size.width, height: geo.size.height * 0.55, alignment: .top)
                                .ignoresSafeArea(.all, edges: .top)
                                .scaleEffect(currentPage == 0 ? 1 : 1.1)
                                .animation(.easeOut(duration: 0.8), value: currentPage)
                        }
                        
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Tu Banca Digital.\nComienza Aqui.")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                                .offset(y: currentPage == 0 ? 0 : 50)
                                .opacity(currentPage == 0 ? 1 : 0)
                                .animation(.easeOut(duration: 0.8).delay(0.2), value: currentPage)
                            
                            Text("Comienza tu viaje hacia\nla riqueza más allá del dinero.")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.8))
                                .offset(y: currentPage == 0 ? 0 : 50)
                                .opacity(currentPage == 0 ? 1 : 0)
                                .animation(.easeOut(duration: 0.8).delay(0.4), value: currentPage)
                        }
                        .padding(.horizontal, 30)
                        .padding(.top, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Spacer()
                    }
                    .tag(0)
                    .ignoresSafeArea(.all, edges: .top)
                    
                    
                    VStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 16) {
                            
                            Text("Su solución\nintegral para\nuna banca\nsegura y\nconveniente")
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(6)
                                .minimumScaleFactor(0.8)
                                .offset(x: currentPage == 1 ? 0 : -50)
                                .opacity(currentPage == 1 ? 1 : 0)
                                .animation(.easeOut(duration: 0.8).delay(0.2), value: currentPage)
                        }
                        .padding(.horizontal, 30)
                        .padding(.top, 80)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Spacer()
                        
                        Image("home2")
                            .resizable()
                            .scaledToFit()
                            .frame(height: geo.size.height * 0.55)
                            .offset(y: currentPage == 1 ? 0 : 100)
                            .opacity(currentPage == 1 ? 1 : 0)
                            .animation(.easeOut(duration: 0.8).delay(0.4), value: currentPage)
                    }
                    .tag(1)
                    
                    
                    VStack(spacing: 0) {
                        VStack(alignment: .leading) {
                            Text("Bienvenida")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.7))
                                .offset(y: currentPage == 2 ? 0 : -20)
                                .opacity(currentPage == 2 ? 1 : 0)
                                .animation(.easeOut(duration: 0.6).delay(0.1), value: currentPage)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 30)
                        .padding(.top, 60)
                        
                        Spacer()
                        
                        
                        Image("home3")
                            .resizable()
                            .scaledToFit()
                            .frame(width: geo.size.width * 0.8)
                            .rotationEffect(.degrees(currentPage == 2 ? -10 : 0))
                            .scaleEffect(currentPage == 2 ? 1 : 0.5)
                            .opacity(currentPage == 2 ? 1 : 0)
                            .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.3), value: currentPage)
                            .padding(.bottom, 40)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Vive globalmente.\nBanca global.")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                                .offset(y: currentPage == 2 ? 0 : 30)
                                .opacity(currentPage == 2 ? 1 : 0)
                                .animation(.easeOut(duration: 0.8).delay(0.5), value: currentPage)
                            
                            Text("Comienza tu viaje hacia\nla riqueza más allá del dinero.")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.8))
                                .offset(y: currentPage == 2 ? 0 : 30)
                                .opacity(currentPage == 2 ? 1 : 0)
                                .animation(.easeOut(duration: 0.8).delay(0.6), value: currentPage)
                        }
                        .padding(.horizontal, 30)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Spacer()
                        
                        Button(action: {
                            withAnimation {
                                authCoordinator.skipOnboarding()
                            }
                        }) {
                            Text("Continuar")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 30)
                                        .stroke(Color.white, lineWidth: 1.5)
                                )
                        }
                        .padding(.horizontal, 40)
                        .padding(.bottom, 50)
                        .offset(y: currentPage == 2 ? 0 : 100)
                        .opacity(currentPage == 2 ? 1 : 0)
                        .animation(.spring().delay(0.8), value: currentPage)
                    }
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .never))
                .ignoresSafeArea(.all, edges: .top)
            }
        }
    }
}


struct CustomCurvedShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height - 100))
        path.addQuadCurve(to: CGPoint(x: 0, y: rect.height), control: CGPoint(x: rect.width * 0.5, y: rect.height + 50))
        path.closeSubpath()
        return path
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AuthCoordinator())
}
