import SwiftUI
import WebKit

/// Uygulamanın ana giriş noktası
@main
struct GoogleHubApp: App {
    var body: some Scene {
        WindowGroup {
            GeometryReader { geometry in
                GoogleHubWebView(size: geometry.size)
                    .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .ignoresSafeArea()
        }
    }
}

/// Yerel HTML kontrol panelini tam ekran gösteren iOS WebView sarmalayıcısı
struct GoogleHubWebView: UIViewRepresentable {
    let size: CGSize

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        // Sıfır boyutlu (beyaz ekran) oluşumunu önlemek için doğrudan ekran boyutunu atıyoruz
        let initialFrame = CGRect(
            origin: .zero,
            size: size.width > 0 && size.height > 0 ? size : UIScreen.main.bounds.size
        )

        let webView = WKWebView(frame: initialFrame, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = UIColor.systemBackground

        // Uygulama paketi içindeki google_dashboard.html (veya ilk .html) dosyasını bul ve yükle
        let htmlURL = Bundle.main.url(forResource: "google_dashboard", withExtension: "html")
            ?? Bundle.main.urls(forResourcesWithExtension: "html", subdirectory: nil)?.first

        if let url = htmlURL,
           let htmlContent = try? String(contentsOf: url, encoding: .utf8),
           !htmlContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            // iOS file:// kısıtlamasına takılmadan tam içerik yükleme
            webView.loadHTMLString(htmlContent, baseURL: URL(string: "https://googlehub.local"))
        } else {
            // HTML dosyası eksik veya boş ise kullanıcıya net bilgi göster
            let fallbackHTML = """
            <!DOCTYPE html>
            <html lang="tr">
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
            </head>
            <body style="font-family:-apple-system,sans-serif;padding:48px 24px;text-align:center;background:#F8FAFD;color:#1E293B;">
                <h2>⚠️ HTML Dosyası Bulunamadı veya Boş</h2>
                <p style="font-size:15px;line-height:1.6;color:#475569;">
                    GitHub deponuzdaki <b>google_dashboard.html</b> dosyasının içine panel HTML kodunun yapıştırıldığından emin olun.
                </p>
            </body>
            </html>
            """
            webView.loadHTMLString(fallbackHTML, baseURL: nil)
        }

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if size.width > 0 && size.height > 0 && uiView.frame.size != size {
            uiView.frame = CGRect(origin: .zero, size: size)
        }
    }

    /// Harici Google servis bağlantılarını (target="_blank") Safari'de açan yardımcı sınıf
    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let url = navigationAction.request.url {
                UIApplication.shared.open(url)
            }
            return nil
        }
    }
}
