import SwiftUI
import WebKit
import AVFoundation

@main
struct NFSU2ModApp: App {
    init() {
        // Ses gecikmesini ve sessiz mod sorununu çöz
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .gameChat, options: [.mixWithOthers, .duckOthers])
            try session.setPreferredIOBufferDuration(0.005) // daha düşük latency
            try session.setActive(true)
        } catch {}
        
        // Ekranın kapanmasını engelle
        UIApplication.shared.isIdleTimerDisabled = true
        
        // iPhone 11 için biraz daha agresif bellek yönetimi
        URLCache.shared.memoryCapacity = 40 * 1024 * 1024   // 40 MB
        URLCache.shared.diskCapacity   = 120 * 1024 * 1024  // 120 MB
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
        
        // --- Performans kritik ayarlar ---
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsAirPlayForMediaPlayback = false
        config.allowsPictureInPictureMediaPlayback = false
        
        // Tek process pool → bellek tasarrufu (iPhone 11 kritik)
        config.processPool = WKProcessPool()
        
        // Kalıcı depo (save'ler için gerekli)
        config.websiteDataStore = .default()
        
        // JavaScript açık
        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        config.defaultWebpagePreferences = prefs
        
        // Daha hızlı render
        config.suppressesIncrementalRendering = true
        
        // Preferences
        let webPrefs = WKPreferences()
        webPrefs.javaScriptCanOpenWindowsAutomatically = false
        config.preferences = webPrefs
        
        let webView = WKWebView(frame: .zero, configuration: config)
        
        // --- UI optimizasyonları ---
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.scrollView.alwaysBounceVertical = false
        webView.scrollView.alwaysBounceHorizontal = false
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.delaysContentTouches = false          // dokunma gecikmesini kaldır
        webView.scrollView.canCancelContentTouches = false
        webView.scrollView.pinchGestureRecognizer?.isEnabled = false
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false
        
        // iPhone 11 için daha az GPU yükü
        if #available(iOS 16.4, *) {
            webView.isInspectable = false
        }
        
        // Oyun sitesini yükle
        let url = URL(string: "https://nfsu2mod.xyz/")!
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 25
        
        // Masaüstü User-Agent (bazı web oyunları mobilde düşük kaliteye düşüyor)
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        
        webView.navigationDelegate = context.coordinator
        webView.load(request)
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Oyun yüklendikten sonra biraz JS enjekte ederek performansı zorla
            let js = """
            // Dokunma gecikmesini azalt
            document.documentElement.style.touchAction = 'none';
            document.body.style.touchAction = 'none';
            document.body.style.overscrollBehavior = 'none';
            document.body.style.userSelect = 'none';
            document.body.style.webkitUserSelect = 'none';
            document.body.style.webkitTouchCallout = 'none';
            
            // Mümkünse düşük kalite / performans modu dene (oyun destekliyorsa)
            if (window.localStorage) {
                try {
                    localStorage.setItem('performanceMode', 'true');
                    localStorage.setItem('quality', 'medium');
                } catch(e) {}
            }
            """
            webView.evaluateJavaScript(js, completionHandler: nil)
        }
    }
}