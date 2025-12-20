import Foundation
import SwiftUI

@MainActor
class AIAdvisorViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let geminiService = GeminiAPIService()
    private let financialDataService = FinancialDataService()
    
    init() {
        
        let welcomeMessage = ChatMessage(
            content: "¡Hola! Soy Zyra AI, tu asistente financiero personal. Puedo ayudarte a entender tus gastos, detectar patrones y darte recomendaciones. ¿En qué puedo ayudarte hoy?",
            isUser: false
        )
        messages.append(welcomeMessage)
    }
    
    func sendMessage(_ text: String) async {
       
        let userMessage = ChatMessage(content: text, isUser: true)
        messages.append(userMessage)
        
        isLoading = true
        errorMessage = nil
        
        do {
            
            let summary = try await financialDataService.generateFinancialSummary()
            
            
            let prompt = createPrompt(userQuestion: text, financialSummary: summary)
            
            
            let aiResponse = try await geminiService.sendMessage(prompt: prompt)
            
           
            let aiMessage = ChatMessage(content: aiResponse, isUser: false)
            messages.append(aiMessage)
            
        } catch {
            print("❌ [AIAdvisor] Error: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
            
            let errorMsg = ChatMessage(
                content: "Lo siento, ocurrió un error al procesar tu pregunta. Por favor intenta de nuevo.",
                isUser: false
            )
            messages.append(errorMsg)
        }
        
        isLoading = false
    }
    
    private func createPrompt(userQuestion: String, financialSummary: FinancialSummary) -> String {
        return """
        Eres Zyra AI, un asistente financiero personal amigable y profesional.
        
        Contexto del usuario:
        \(financialSummary.formattedSummary)
        
        Instrucciones:
        - Responde de forma amigable, concisa y directa
        - Usa el nombre del usuario cuando sea apropiado
        - Proporciona insights específicos basados en los datos
        - Si detectas patrones preocupantes, menciónalos con tacto
        - Ofrece recomendaciones prácticas
        - Usa emojis ocasionalmente para hacer la conversación más amena
        - Mantén las respuestas en 3-4 párrafos máximo
        
        Pregunta del usuario: \(userQuestion)
        
        Responde en español:
        """
    }
    
    func clearChat() {
        messages.removeAll()
        let welcomeMessage = ChatMessage(
            content: "¡Hola! Soy Zyra AI, tu asistente financiero personal. Puedo ayudarte a entender tus gastos, detectar patrones y darte recomendaciones. ¿En qué puedo ayudarte hoy?",
            isUser: false
        )
        messages.append(welcomeMessage)
    }
}
