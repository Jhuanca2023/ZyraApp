import Foundation
import SafariServices
import SwiftUI

class FintocWidgetManager: NSObject, ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiService = FintocAPIService()
    private let config = FintocConfig.shared
    
    func getWidgetURL() async throws -> URL {
        print("🔗 [Fintoc] Generating Widget URL...")
        
        let linkToken = try await apiService.createLinkToken()
        
        guard var components = URLComponents(string: config.widgetURL) else {
            throw FintocError.unknownError("Invalid widget URL")
        }
        
        components.queryItems = [
            URLQueryItem(name: "public_key", value: config.publicKey),
            URLQueryItem(name: "widget_token", value: linkToken)
        ]
        
        guard let url = components.url else {
            throw FintocError.unknownError("Failed to create widget URL")
        }
        
        print("✅ [Fintoc] Widget URL generated: \(url)")
        return url
    }
}

struct FintocWidgetView: UIViewControllerRepresentable {
    let url: URL
    let onSuccess: (String) -> Void
    let onError: (String) -> Void
    let onExit: () -> Void
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let safari = SFSafariViewController(url: url)
        safari.delegate = context.coordinator
        safari.dismissButtonStyle = .close
        return safari
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, SFSafariViewControllerDelegate {
        var parent: FintocWidgetView
        
        init(_ parent: FintocWidgetView) {
            self.parent = parent
        }
        
        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            print("🚪 [Fintoc Widget] User closed Safari")
            parent.onExit()
        }
    }
}
