import SwiftUI
import WebKit
import AVFoundation

@main
struct NFSU2ModApp: App {
    init() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .gameChat, options: [.mixWithOthers])
            try session.setPreferredIOBufferDuration(0.003)
            try session.setActive(true)
        } catch {}
        
        UIApplication.shared.isIdleTimerDisabled = true
        
        URLCache.shared.memoryCapacity = 24 * 1024 * 1024
        URLCache.shared.diskCapacity = 60 * 1024 * 1024
    }

    var body: some Scene {
        WindowGroup {
            FullScreenWebView()
                .ignoresSafeArea(.all)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
                .preferredColorScheme(.dark)
                .defersSystemGestures(on: .all)
        }
    }
}

// MARK: - Full Screen WebView
struct FullScreenWebView: UIViewControllerRepresentable {
    
    func makeUIViewController(context: Context) -> WebViewController {
        WebViewController()
    }
    
    func updateUIViewController(_ uiViewController: WebViewController, context: Context) {}
}

class WebViewController: UIViewController, WKNavigationDelegate {
    
    var webView: WKWebView!
    
    override var prefersStatusBarHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        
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
        
        // Safe area'yı sıfırlayan özel WebView
        webView = FullScreenWKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.backgroundColor = .black
        webView.isOpaque = true
        webView.scrollView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.bounces = false
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.contentInset = .zero
        webView.scrollView.scrollIndicatorInsets = .zero
        webView.scrollView.delaysContentTouches = false
        webView.scrollView.pinchGestureRecognizer?.isEnabled = false
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false
        webView.navigationDelegate = self
        
        if #available(iOS 16.4, *) {
            webView.isInspectable = false
        }
        
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        
        view.addSubview(webView)
        
        let url = URL(string: "https://nfsu2mod.xyz/")!
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        webView.load(request)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        webView.frame = view.bounds
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let js = """
        var meta = document.querySelector('meta[name=viewport]');
        if (!meta) {
            meta = document.createElement('meta');
            meta.name = 'viewport';
            document.head.appendChild(meta);
        }
        meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover';
        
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
                right: 0 !important;
                bottom: 0 !important;
            }
            canvas, #canvas, .game-container, #game, body > div {
                width: 100vw !important;
                height: 100vh !important;
                max-width: none !important;
                max-height: none !important;
                object-fit: fill !important;
            }
        `;
        document.head.appendChild(style);
        
        document.documentElement.style.touchAction = 'manipulation';
        document.body.style.touchAction = 'manipulation';
        document.body.style.userSelect = 'none';
        document.body.style.webkitUserSelect = 'none';
        document.body.style.webkitTouchCallout = 'none';
        """
        webView.evaluateJavaScript(js, completionHandler: nil)
    }
}

// Safe Area'yı tamamen sıfırlayan özel WebView
class FullScreenWKWebView: WKWebView {
    override var safeAreaInsets: UIEdgeInsets {
        return .zero
    }
}