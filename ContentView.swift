import SwiftUI
import WebKit
import AVFoundation

@main
struct NFSU2ModApp: App {
    init() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .gameChat, options: [.mixWithOthers, .duckOthers])
            try session.setPreferredIOBufferDuration(0.005)
            try session.setActive(true)
        } catch {}
        
        UIApplication.shared.isIdleTimerDisabled = true
        
        URLCache.shared.memoryCapacity = 40 * 1024 * 1024
        URLCache.shared.diskCapacity   = 120 * 1024 * 1024
    }

    var body: some Scene {
        WindowGroup {
            WebViewContainer()
                .ignoresSafeArea(.all)
                .statusBar(hidden: true)
                .persistentSystemOverlays(.hidden)
                .preferredColorScheme(.dark)
        }
    }
}

struct WebViewContainer: UIViewRepresentable {
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsAirPlayForMediaPlayback = false
        config.allowsPictureInPictureMediaPlayback = false
        config.processPool = WKProcessPool()
        config.websiteDataStore = .default()
        config.suppressesIncrementalRendering = true
        
        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        config.defaultWebpagePreferences = prefs
        
        let webPrefs = WKPreferences()
        webPrefs.javaScriptCanOpenWindowsAutomatically = false
        config.preferences = webPrefs
        
        let webView = WKWebView(frame: .zero, configuration: config)
        
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        
        // Menüde kaydırma açık olsun, sadece bounce ve pinch kapalı
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.bounces = false
        webView.scrollView.alwaysBounceVertical = false
        webView.scrollView.alwaysBounceHorizontal = false
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.delaysContentTouches = false
        webView.scrollView.pinchGestureRecognizer?.isEnabled = false
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false
        
        if #available(iOS 16.4, *) {
            webView.isInspectable = false
        }
        
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        
        let url = URL(string: "https://nfsu2mod.xyz/")!
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 25
        
        webView.navigationDelegate = context.coordinator
        webView.load(request)
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Sadece gereksiz seçimleri ve zoom'u kapat, kaydırmayı bozma
            let js = """
            document.documentElement.style.webkitUserSelect = 'none';
            document.body.style.webkitUserSelect = 'none';
            document.body.style.webkitTouchCallout = 'none';
            document.body.style.overscrollBehavior = 'none';
            """
            webView.evaluateJavaScript(js, completionHandler: nil)
        }
    }
}