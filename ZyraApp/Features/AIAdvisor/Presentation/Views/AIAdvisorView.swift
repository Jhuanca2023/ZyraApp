import SwiftUI

struct AIAdvisorView: View {
    @StateObject private var viewModel = AIAdvisorViewModel()
    @EnvironmentObject private var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var tabBarManager: TabBarManager
    @Environment(\.dismiss) private var dismiss
    @State private var messageText = ""
    @State private var showUpgradeAlert = false
    @State private var showPremiumSheet = false
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Zyra AI")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 8, height: 8)
                            Text("En línea")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        viewModel.clearChat()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#5B259F"))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)
                
               
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                            
                            if viewModel.isLoading {
                                HStack {
                                    TypingIndicator()
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.vertical, 20)
                    }
                    .onChange(of: viewModel.messages.count) { _, _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
             
                HStack(spacing: 12) {
                    TextField("Escribe tu pregunta...", text: $messageText, axis: .vertical)
                        .padding(12)
                        .background(Color.white)
                        .cornerRadius(20)
                        .focused($isTextFieldFocused)
                        .lineLimit(1...4)
                    
                    Button(action: {
                        sendMessage()
                    }) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(messageText.isEmpty ? .gray : Color(hex: "#5B259F"))
                    }
                    .disabled(messageText.isEmpty || viewModel.isLoading)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            tabBarManager.hide()
            checkPremiumStatus()
        }
        .onDisappear {
            tabBarManager.show()
        }
        .alert("Premium Requerido", isPresented: $showUpgradeAlert) {
            Button("Cerrar", role: .cancel) {
                dismiss()
            }
            Button("Ver Premium") {
                showPremiumSheet = true
            }
        } message: {
            Text("Zyra AI es una funcionalidad exclusiva para usuarios Premium. Actualiza tu plan para acceder.")
        }
        .fullScreenCover(isPresented: $showPremiumSheet) {
            PremiumView()
                .environmentObject(tabBarManager)
        }
    }
    
    private func checkPremiumStatus() {
        guard let subscription = subscriptionViewModel.subscription else {
            showUpgradeAlert = true
            return
        }
        
        if !subscription.isPremium {
            showUpgradeAlert = true
        }
    }
    
    private func sendMessage() {
        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        messageText = ""
        isTextFieldFocused = false
        
        Task {
            await viewModel.sendMessage(text)
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.system(size: 15))
                    .foregroundColor(message.isUser ? .white : .black)
                    .padding(12)
                    .background(
                        message.isUser
                        ? LinearGradient(
                            colors: [Color(hex: "#5B259F"), Color(hex: "#7B3FBF")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        : LinearGradient(
                            colors: [Color.white, Color.white],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                Text(message.timestamp, style: .time)
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: message.isUser ? .trailing : .leading)
            
            if !message.isUser {
                Spacer()
            }
        }
        .padding(.horizontal, 20)
    }
}

struct TypingIndicator: View {
    @State private var animating = false
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.gray)
                    .frame(width: 8, height: 8)
                    .scaleEffect(animating ? 1.0 : 0.5)
                    .animation(
                        Animation.easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                        value: animating
                    )
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .onAppear {
            animating = true
        }
    }
}

#Preview {
    NavigationStack {
        AIAdvisorView()
            .environmentObject(SubscriptionViewModel())
    }
}
