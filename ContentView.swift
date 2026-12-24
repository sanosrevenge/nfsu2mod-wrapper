import SwiftUI
import WebKit
import AVFoundation

@main
struct NFSU2ModApp: App {
    init() {
        // Sessiz modda bile ses çıkmasını ve gecikmenin azalmasını sağlar
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        // Ekranın oyun sırasında kapanmasını engeller
        UIApplication.shared.isIdleTimerDisabled = true
    }

    var body: some Scene {
        WindowGroup {
            WebViewContainer(url: URL(string: "https://nfsu2mod.xyz/")!)
                .ignoresSafeArea(.all)
                .statusBar(hidden: true)
                .persistentSystemOverlays(.hidden)
        }
    }
}

struct WebViewContainer: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        
        // Bellek taşmasını önlemek için tek bir process pool ve varsayılan kalıcı veri deposu
        config.websiteDataStore = .default()
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false

        // Hız ve dokunma tepkisi için gereksiz kaydırma gecikmelerini kapat
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.pinchGestureRecognizer?.isEnabled = false

        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 30)
        webView.load(request)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
