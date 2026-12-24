import Foundation
import WebKit

final class BrowserModel: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    static let homePage = "https://www.roblox.com/"

    static let failureMessage = "Die Seite konnte nicht geladen werden. Prüfe die Adresse und deine Internetverbindung. Manche Seiten gehen nur über https://."

    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var progress: Double = 0
    @Published var address = ""
    @Published var errorMessage: String?

    weak var webView: WKWebView?
    private var observations: [NSKeyValueObservation] = []
    private var lastAttemptedURL: URL?

    func attach(_ webView: WKWebView) {
        self.webView = webView
        webView.navigationDelegate = self
        webView.uiDelegate = self

        // No ".initial" here: attach() runs while SwiftUI builds the view,
        // and publishing during a view update is not allowed.
        observations = [
            webView.observe(\.canGoBack, options: [.new]) { [weak self] view, _ in
                self?.canGoBack = view.canGoBack
            },
            webView.observe(\.canGoForward, options: [.new]) { [weak self] view, _ in
                self?.canGoForward = view.canGoForward
            },
            webView.observe(\.isLoading, options: [.new]) { [weak self] view, _ in
                self?.isLoading = view.isLoading
            },
            webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                self?.progress = view.estimatedProgress
            },
            webView.observe(\.url, options: [.new]) { [weak self] view, _ in
                self?.address = view.url?.absoluteString ?? ""
            }
        ]
    }

    /// Turns user input into a URL. Plain words become a DuckDuckGo search.
    static func url(for input: String) -> URL? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }

        let lowercased = text.lowercased()
        if lowercased.hasPrefix("https://") || lowercased.hasPrefix("http://") {
            return URL(string: text)
        }
        if text.contains(" ") || !text.contains(".") {
            var components = URLComponents(string: "https://duckduckgo.com/")
            components?.queryItems = [URLQueryItem(name: "q", value: text)]
            return components?.url
        }
        return URL(string: "https://" + text)
    }

    func load(_ input: String) {
        guard let url = Self.url(for: input) else { return }
        errorMessage = nil
        lastAttemptedURL = url
        webView?.load(URLRequest(url: url))
    }

    func retry() {
        guard let url = lastAttemptedURL else {
            openHome()
            return
        }
        errorMessage = nil
        webView?.load(URLRequest(url: url))
    }

    func goBack() {
        errorMessage = nil
        webView?.goBack()
    }

    func goForward() {
        errorMessage = nil
        webView?.goForward()
    }

    func openHome() {
        load(Self.homePage)
    }

    func reloadOrStop() {
        guard let webView else { return }
        if errorMessage != nil {
            retry()
        } else if webView.isLoading {
            webView.stopLoading()
        } else if webView.url != nil {
            webView.reload()
        } else {
            openHome()
        }
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        errorMessage = nil
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        showFailure(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showFailure(error)
    }

    private func showFailure(_ error: Error) {
        let nsError = error as NSError
        // Ignore loads the user cancelled, e.g. by tapping another link.
        if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled {
            return
        }
        // Ignore "frame load interrupted", e.g. a redirect to another app.
        if nsError.domain == "WebKitErrorDomain" && nsError.code == 102 {
            return
        }
        errorMessage = Self.failureMessage
    }

    // MARK: - WKUIDelegate

    // Opens links that ask for a new window in the same web view.
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}
