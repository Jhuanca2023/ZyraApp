import Foundation
@preconcurrency import WebKit
import SwiftUI

class FintocWidgetManager: NSObject, ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiService = FintocAPIService()
    private let config = FintocConfig.shared
    
    func getWidgetURL() async throws -> URL {
        print("🔗 [Fintoc] Generating Widget URL...")
        
        let linkToken = try await apiService.createLinkToken()
        print("✅ [Fintoc] Link token created: \(linkToken)")
        
        guard var components = URLComponents(string: config.widgetURL) else {
            print("❌ [Fintoc] Error: Invalid widget URL config: \(config.widgetURL)")
            throw FintocError.unknownError("Invalid widget URL")
        }
        
        components.queryItems = [
            URLQueryItem(name: "public_key", value: config.publicKey),
            URLQueryItem(name: "widget_token", value: linkToken)
        ]
        
        guard let url = components.url else {
            print("❌ [Fintoc] Error: Failed to construct final URL from components")
            throw FintocError.unknownError("Failed to create widget URL")
        }
        
        print("✅ [Fintoc] Final Widget URL: \(url.absoluteString)")
        return url
    }
}

struct FintocWidgetView: UIViewRepresentable {
    let url: URL
    let onSuccess: (String) -> Void
    let onError: (String) -> Void
    let onExit: () -> Void
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        
        // Log all navigation attempts
        print("🌐 [Fintoc WebView] Loading URL: \(url.absoluteString)")
        let request = URLRequest(url: url)
        webView.load(request)
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: FintocWidgetView
        
        init(_ parent: FintocWidgetView) {
            self.parent = parent
        }
        
        // WKNavigationDelegate methods
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            print("⏳ [Fintoc WebView] Started loading...")
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("✅ [Fintoc WebView] Finished loading")
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("❌ [Fintoc WebView] Navigation failed with error: \(error.localizedDescription)")
            parent.onError(error.localizedDescription)
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("❌ [Fintoc WebView] Provisional navigation failed: \(error.localizedDescription)")
            
            if (error as NSError).code == -1003 { // NSURLErrorCannotFindServer
                print("🚨 [Fintoc WebView] Error: Could not find server. Check connectivity or URL validity.")
            }
            
            parent.onError(error.localizedDescription)
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = navigationAction.request.url {
                print("🌍 [Fintoc WebView] Navigating to: \(url.absoluteString)")
                
                // Fintoc usually redirects to certain URLs or uses events.
                // If using standard redirect-based flow:
                if url.absoluteString.contains("link_token=") && url.absoluteString.contains("result=success") {
                    // Extract linkId if present in URL
                    if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
                       let linkId = components.queryItems?.first(where: { $0.name == "link_token" })?.value {
                        parent.onSuccess(linkId)
                    }
                    decisionHandler(.cancel)
                    return
                }
                
                if url.absoluteString.contains("result=error") {
                    parent.onError("Error en la vinculación de Fintoc")
                    decisionHandler(.cancel)
                    return
                }
            }
            decisionHandler(.allow)
        }
    }
}
