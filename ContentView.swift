import SwiftUI
import WebKit
import AVFoundation

@main
struct NFSU2ModApp: App {
    init() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .gameChat, options: [.mixWithOthers])
            try session.setPreferredIOBufferDuration(0.004)
            try session.setActive(true)
        } catch {}
        
        UIApplication.shared.isIdleTimerDisabled = true
        
        URLCache.shared.memoryCapacity = 28 * 1024 * 1024
        URLCache.shared.diskCapacity = 70 * 1024 * 1024
    }

    var body: some Scene {
        WindowGroup {
            WebViewContainer()
                .ignoresSafeArea(.all)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
                .preferredColorScheme(.dark)
                .defersSystemGestures(on: .all)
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
        
        let pagePrefs = WKWebpagePreferences()
        pagePrefs.allowsContentJavaScript = true
        config.defaultWebpagePreferences = pagePrefs
        
        let prefs = WKPreferences()
        prefs.javaScriptCanOpenWindowsAutomatically = false
        config.preferences = prefs
        
        let webView = WKWebView(frame: .zero, configuration: config)
        
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.bounces = false
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.delaysContentTouches = false
        webView.scrollView.canCancelContentTouches = true
        webView.scrollView.pinchGestureRecognizer?.isEnabled = false
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false
        
        if #available(iOS 16.4, *) {
            webView.isInspectable = false
        }
        
        // Masaüstü User-Agent
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        
        let url = URL(string: "https://nfsu2mod.xyz/")!
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 20
        
        webView.navigationDelegate = context.coordinator
        webView.load(request)
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Tam ekran + performans JS enjeksiyonu
            let js = """
            // Viewport ve tam ekran zorla
            var meta = document.querySelector('meta[name=viewport]');
            if (!meta) {
                meta = document.createElement('meta');
                meta.name = 'viewport';
                document.head.appendChild(meta);
            }
            meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover';
            
            // CSS ile her şeyi ekrana yay
            var style = document.createElement('style');
            style.innerHTML = `
                html, body {
                    margin: 0 !important;
                    padding: 0 !important;
                    width: 100% !important;
                    height: 100% !important;
                    overflow: hidden !important;
                    background: #000 !important;
                    position: fixed !important;
                    top: 0 !important;
                    left: 0 !important;
                }
                canvas, #canvas, .game-container, #game {
                    width: 100vw !important;
                    height: 100vh !important;
                    max-width: 100vw !important;
                    max-height: 100vh !important;
                    object-fit: contain !important;
                }
            `;
            document.head.appendChild(style);
            
            // Dokunma optimizasyonu
            document.documentElement.style.touchAction = 'manipulation';
            document.body.style.touchAction = 'manipulation';
            document.body.style.userSelect = 'none';
            document.body.style.webkitUserSelect = 'none';
            document.body.style.webkitTouchCallout = 'none';
            document.body.style.overscrollBehavior = 'none';
            """
            webView.evaluateJavaScript(js, completionHandler: nil)
        }
    }
}