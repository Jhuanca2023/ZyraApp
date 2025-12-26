import Foundation
@preconcurrency import WebKit
import SwiftUI

class FintocWidgetManager: NSObject, ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiService = FintocAPIService()
    private let config = FintocConfig.shared
    
    func getWidgetToken() async throws -> String {
        let widgetToken = try await apiService.createLinkToken()
        return widgetToken
    }

    func exchange(exchangeToken: String) async throws -> FintocLink {
        guard !exchangeToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw FintocError.invalidToken
        }
        return try await apiService.exchange(exchangeToken: exchangeToken)
    }
}

struct FintocWidgetView: UIViewRepresentable {
    let widgetToken: String
    let onSuccess: (String) -> Void
    let onError: (String) -> Void
    let onExit: () -> Void
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let userContentController = WKUserContentController()
        userContentController.add(context.coordinator, name: "fintoc")
        configuration.userContentController = userContentController

        if #available(iOS 14.0, *) {
            configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        }
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = false

        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"

        let publicKey = FintocConfig.shared.publicKey
        let html = Self.makeWidgetHTML(publicKey: publicKey, widgetToken: widgetToken)
        webView.loadHTMLString(html, baseURL: URL(string: "https://js.fintoc.com/v1/"))
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    private static func makeWidgetHTML(publicKey: String, widgetToken: String) -> String {
        let escapedPublicKey = publicKey.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        let escapedWidgetToken = widgetToken.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")

        return """
        <!doctype html>
        <html>
          <head>
            <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0, maximum-scale=1.0\" />
            <script src=\"https://js.fintoc.com/v1/\"></script>
          </head>
          <body style=\"margin:0;padding:0;background:#fff;\">
            <script>
              function post(msg) {
                try { window.webkit.messageHandlers.fintoc.postMessage(msg); } catch (e) {}
              }

              (function () {
                var started = false;
                var startedAt = Date.now();
                function start() {
                  if (started) return;

                  if (!window.Fintoc || !window.Fintoc.create) {
                    if (Date.now() - startedAt > 15000) {
                      post({ type: 'error', message: 'Fintoc JS did not load (timeout)' });
                      return;
                    }
                    setTimeout(start, 150);
                    return;
                  }

                  started = true;

                  try {
                    const widget = window.Fintoc.create({
                      publicKey: \"\(escapedPublicKey)\",
                      widgetToken: \"\(escapedWidgetToken)\",
                      onSuccess: (linkIntent) => {
                        post({ type: 'success', payload: linkIntent });
                      },
                      onExit: () => {
                        post({ type: 'exit' });
                      },
                      onEvent: (eventName, metadata) => {
                        post({ type: 'event', eventName: eventName, metadata: metadata });
                      },
                    });
                    widget.open();
                  } catch (e) {
                    post({ type: 'error', message: (e && e.message) ? e.message : String(e) });
                  }
                }

                if (document.readyState === 'complete' || document.readyState === 'interactive') {
                  start();
                } else {
                  window.addEventListener('load', start);
                  document.addEventListener('DOMContentLoaded', start);
                }
              })();
            </script>
          </body>
        </html>
        """
    }

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler, WKUIDelegate {
        var parent: FintocWidgetView
        
        init(_ parent: FintocWidgetView) {
            self.parent = parent
        }

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == "fintoc" else { return }

            if let body = message.body as? [String: Any],
               let type = body["type"] as? String {
                switch type {
                case "success":
                    if let payload = body["payload"] as? [String: Any] {
                        let exchangeToken = (payload["exchangeToken"] as? String) ?? (payload["exchange_token"] as? String) ?? ""
                        parent.onSuccess(exchangeToken)
                    } else {
                        parent.onSuccess("")
                    }
                case "exit":
                    parent.onExit()
                case "error":
                    let message = body["message"] as? String ?? "Error abriendo Fintoc Widget"
                    parent.onError(message)
                default:
                    break
                }
            }
        }
        
        
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.onError(error.localizedDescription)
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            let nsError = error as NSError
            _ = nsError
            parent.onError(error.localizedDescription)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            parent.onError("Fintoc Widget se cerró inesperadamente. Intenta de nuevo.")
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = navigationAction.request.url {
                _ = url
            }
            decisionHandler(.allow)
        }
    }
}
