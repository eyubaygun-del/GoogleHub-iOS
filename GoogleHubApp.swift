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

/// Kontrol panelini tam ekran gösteren iOS WebView bileşeni
struct GoogleHubWebView: UIViewRepresentable {
    let size: CGSize

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true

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

        // Önce pakette dolu bir HTML dosyası varsa onu kullan, yoksa doğrudan gömülü panel kodunu yükle
        if let url = Bundle.main.url(forResource: "google_dashboard", withExtension: "html"),
           let fileHTML = try? String(contentsOf: url, encoding: .utf8),
           fileHTML.trimmingCharacters(in: .whitespacesAndNewlines).count > 500 {
            webView.loadHTMLString(fileHTML, baseURL: URL(string: "https://googlehub.local"))
        } else {
            webView.loadHTMLString(Self.embeddedDashboardHTML, baseURL: URL(string: "https://googlehub.local"))
        }

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if size.width > 0 && size.height > 0 && uiView.frame.size != size {
            uiView.frame = CGRect(origin: .zero, size: size)
        }
    }

    /// Harici Google servis bağlantılarını Safari'de açan yardımcı sınıf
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

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            if let url = navigationAction.request.url,
               (url.scheme == "http" || url.scheme == "https"),
               url.host != "googlehub.local" {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
    }

    /// Kontrol panelinin tam ve bağımsız HTML kodu (Swift Raw String)
    static let embeddedDashboardHTML: String = #"""
<!DOCTYPE html>
<html lang="tr" class="light">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover" />
  <meta name="apple-mobile-web-app-capable" content="yes" />
  <meta name="mobile-web-app-capable" content="yes" />
  <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent" />
  <meta name="apple-mobile-web-app-title" content="Google Hub" />
  <meta name="theme-color" content="#4285F4" />
  <title>Google Ekosistemi Kontrol Merkezi</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet">
  <script>
    tailwind.config = {
      darkMode: 'class',
      theme: {
        extend: {
          fontFamily: {
            sans: ['Inter', 'system-ui', 'sans-serif'],
            display: ['Plus Jakarta Sans', 'Inter', 'sans-serif'],
          },
          colors: {
            google: {
              blue: '#4285F4',
              red: '#EA4335',
              yellow: '#FBBC05',
              green: '#34A853',
              surface: '#F8FAFD',
              darkSurface: '#0B1120',
              darkCard: '#151E32'
            }
          }
        }
      }
    }
  </script>
  <style>
    ::-webkit-scrollbar { width: 6px; height: 6px; }
    ::-webkit-scrollbar-track { background: transparent; }
    ::-webkit-scrollbar-thumb { background: rgba(148, 163, 184, 0.4); border-radius: 9999px; }
    .google-gradient-border { background: linear-gradient(90deg, #4285F4, #EA4335, #FBBC05, #34A853); }
    .gemini-glow { background: linear-gradient(135deg, rgba(66,133,244,0.12), rgba(168,85,247,0.12), rgba(234,67,53,0.08)); }
    @keyframes fadeSlideUp {
      from { opacity: 0; transform: translateY(10px); }
      to { opacity: 1; transform: translateY(0); }
    }
    .animate-card { animation: fadeSlideUp 0.35s ease-out forwards; }
    .ios-safe-top { padding-top: max(0.75rem, env(safe-area-inset-top)); }
    .ios-safe-bottom { padding-bottom: max(0.65rem, env(safe-area-inset-bottom)); }
  </style>
</head>
<body class="bg-google-surface text-slate-800 dark:bg-google-darkSurface dark:text-slate-100 transition-colors duration-200 min-h-screen flex flex-col overflow-x-hidden">

  <div class="h-1 w-full google-gradient-border fixed top-0 left-0 z-50"></div>

  <header class="sticky top-0 z-40 bg-white/95 dark:bg-google-darkCard/95 backdrop-blur-md border-b border-slate-200/80 dark:border-slate-800 px-3 sm:px-6 ios-safe-top pb-2.5">
    <div class="max-w-[1600px] mx-auto flex items-center justify-between gap-2 sm:gap-3">
      <div class="flex items-center gap-2.5 shrink-0">
        <button id="mobileMenuBtn" aria-label="Menüyü Aç" class="lg:hidden p-2 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-800 text-slate-600 dark:text-slate-300 transition">
          <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M4 6h16M4 12h16M4 18h16"/></svg>
        </button>
        <div class="flex items-center gap-2 cursor-pointer" onclick="switchCategory('all')">
          <div class="w-9 h-9 rounded-xl bg-white dark:bg-slate-800 shadow-sm border border-slate-200 dark:border-slate-700 flex items-center justify-center">
            <svg class="w-5 h-5" viewBox="0 0 24 24">
              <path fill="#4285F4" d="M23.745 12.27c0-.7-.06-1.4-.19-2.07H12v4.51h6.6c-.29 1.52-1.14 2.82-2.4 3.68v3.05h3.88c2.27-2.09 3.665-5.17 3.665-9.17Z"/>
              <path fill="#34A853" d="M12 24c3.24 0 5.95-1.08 7.93-2.91l-3.88-3.05c-1.08.72-2.45 1.16-4.05 1.16-3.12 0-5.77-2.11-6.72-4.96H1.29v3.14C3.26 21.3 7.31 24 12 24Z"/>
              <path fill="#FBBC05" d="M5.28 14.24c-.24-.72-.38-1.49-.38-2.24s.14-1.52.38-2.24V6.62H1.29C.47 8.24 0 10.06 0 12s.47 3.76 1.29 5.38l3.99-3.14Z"/>
              <path fill="#EA4335" d="M12 4.75c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.31 0 3.26 2.7 1.29 6.62l3.99 3.14c.95-2.85 3.6-4.96 6.72-4.96Z"/>
            </svg>
          </div>
          <div class="hidden sm:block">
            <h1 class="font-display font-bold text-base tracking-tight leading-none text-slate-900 dark:text-white">Google <span class="text-google-blue font-semibold">Hub</span></h1>
            <p class="text-[11px] text-slate-500 dark:text-slate-400 mt-0.5 flex items-center gap-1">
              <span class="w-1.5 h-1.5 rounded-full bg-google-green inline-block"></span> Tüm Servisler Bağlı
            </p>
          </div>
        </div>
      </div>

      <div class="flex-1 max-w-2xl mx-1">
        <div class="relative flex items-center bg-slate-100/90 dark:bg-slate-800/90 focus-within:bg-white dark:focus-within:bg-slate-800 focus-within:ring-2 focus-within:ring-google-blue/40 border border-slate-200/70 dark:border-slate-700 rounded-full px-3 py-1.5 transition-all shadow-sm">
          <svg class="w-4 h-4 text-slate-400 shrink-0 mr-2" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><path stroke-linecap="round" d="m21 21-4.3-4.3"/></svg>
          <input id="omniSearchInput" type="text" placeholder="Google'da ara veya araçları filtrele..." class="w-full bg-transparent text-xs sm:text-sm focus:outline-none text-slate-800 dark:text-slate-100 placeholder-slate-400" />
          <button id="clearSearchBtn" class="hidden text-xs text-slate-400 hover:text-slate-600 dark:hover:text-slate-200 px-1.5">✕</button>
          <button onclick="executeWebSearch()" class="ml-1 px-2.5 py-1 rounded-full bg-google-blue hover:bg-blue-600 text-white text-xs font-semibold transition shrink-0">Ara</button>
        </div>
      </div>

      <div class="flex items-center gap-1 sm:gap-2 shrink-0">
        <button id="themeToggleBtn" title="Açık / Koyu Tema" class="p-2 rounded-full hover:bg-slate-100 dark:hover:bg-slate-800 text-slate-600 dark:text-slate-300 transition">
          <svg id="sunIcon" class="w-5 h-5 hidden dark:block text-amber-400" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="4"/><path d="M12 2v2m0 16v2M4.93 4.93l1.41 1.41m11.32 11.32 1.41 1.41M2 12h2m16 0h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41"/></svg>
          <svg id="moonIcon" class="w-5 h-5 block dark:hidden" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/></svg>
        </button>

        <div class="relative">
          <button id="appLauncherBtn" title="Google Uygulamaları" class="p-2 rounded-full hover:bg-slate-100 dark:hover:bg-slate-800 text-slate-600 dark:text-slate-300 transition">
            <svg class="w-5 h-5" fill="currentColor" viewBox="0 0 24 24">
              <path d="M6 8c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm6 12c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm-6 0c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm0-6c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm6 0c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm6-10c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm-6 4c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm6 6c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm0 6c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2z"/>
            </svg>
          </button>

          <div id="appLauncherMenu" class="hidden absolute right-0 mt-2 w-80 bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 rounded-3xl shadow-2xl p-4 z-50">
            <div class="flex items-center justify-between px-2 pb-3 border-b border-slate-100 dark:border-slate-800">
              <span class="text-xs font-semibold uppercase tracking-wider text-slate-500">Hızlı Google Başlatıcı</span>
              <span class="text-[11px] text-google-blue font-medium">24 Araç Aktif</span>
            </div>
            <div id="waffleGrid" class="grid grid-cols-3 gap-2 max-h-80 overflow-y-auto pt-3 pr-1"></div>
          </div>
        </div>
      </div>
    </div>
  </header>

  <div class="flex-1 max-w-[1600px] w-full mx-auto flex relative">
    <div id="sidebarBackdrop" class="hidden fixed inset-0 bg-slate-900/50 backdrop-blur-xs z-30 lg:hidden"></div>

    <aside id="sidebar" class="fixed lg:sticky top-[57px] left-0 h-[calc(100vh-57px)] w-64 bg-white dark:bg-google-darkCard border-r border-slate-200/80 dark:border-slate-800 p-4 flex flex-col justify-between z-30 transform -translate-x-full lg:translate-x-0 transition-transform duration-200 overflow-y-auto shrink-0">
      <div class="space-y-6">
        <div class="relative">
          <button id="quickCreateBtn" class="w-full py-3 px-4 rounded-2xl bg-white dark:bg-slate-800 hover:bg-slate-50 dark:hover:bg-slate-700/80 border border-slate-200 dark:border-slate-700 shadow-sm flex items-center gap-3 font-semibold text-sm text-slate-800 dark:text-white transition">
            <svg class="w-5 h-5" viewBox="0 0 24 24">
              <path fill="#34A853" d="M10 14v6h4v-6z"/><path fill="#4285F4" d="M14 10h6v4h-6z"/><path fill="#FBBC05" d="M4 10h6v4H4z"/><path fill="#EA4335" d="M10 4h4v6h-4z"/>
            </svg>
            <span>Yeni Oluştur</span>
          </button>
          <div id="quickCreateDropdown" class="hidden mt-2 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl shadow-lg p-1.5 space-y-1">
            <button onclick="openComposeModal(); closeQuickCreate()" class="w-full text-left px-3 py-2 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-700 text-xs font-medium flex items-center gap-2.5">
              <span class="w-2 h-2 rounded-full bg-google-red"></span> Yeni Gmail İletisi
            </button>
            <button onclick="createDriveDoc('Google Dokümanlar'); closeQuickCreate()" class="w-full text-left px-3 py-2 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-700 text-xs font-medium flex items-center gap-2.5">
              <span class="w-2 h-2 rounded-full bg-google-blue"></span> Yeni Google Doküman
            </button>
            <button onclick="createDriveDoc('Google E-Tablolar'); closeQuickCreate()" class="w-full text-left px-3 py-2 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-700 text-xs font-medium flex items-center gap-2.5">
              <span class="w-2 h-2 rounded-full bg-google-green"></span> Yeni Google E-Tablo
            </button>
            <button onclick="focusKeepInput(); closeQuickCreate()" class="w-full text-left px-3 py-2 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-700 text-xs font-medium flex items-center gap-2.5">
              <span class="w-2 h-2 rounded-full bg-google-yellow"></span> Yeni Keep Notu
            </button>
          </div>
        </div>

        <nav class="space-y-1" id="categoryNav">
          <p class="px-3 text-[11px] font-semibold uppercase tracking-wider text-slate-400 mb-2">Çalışma Alanları</p>
          <button data-cat="all" onclick="switchCategory('all')" class="nav-btn active w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium bg-blue-50 dark:bg-blue-950/50 text-google-blue transition">
            <span class="flex items-center gap-3"><span>🏠</span> Genel Bakış</span>
            <span class="text-xs px-2 py-0.5 rounded-full bg-blue-100 dark:bg-blue-900/60">Tümü</span>
          </button>
          <button data-cat="workspace" onclick="switchCategory('workspace')" class="nav-btn w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition">
            <span class="flex items-center gap-3"><span>📁</span> Workspace & Mail</span>
          </button>
          <button data-cat="ai" onclick="switchCategory('ai')" class="nav-btn w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition">
            <span class="flex items-center gap-3"><span>✨</span> Gemini & Çeviri</span>
          </button>
          <button data-cat="explore" onclick="switchCategory('explore')" class="nav-btn w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition">
            <span class="flex items-center gap-3"><span>🗺️</span> Haritalar & Medya</span>
          </button>
          <button data-cat="directory" onclick="switchCategory('directory')" class="nav-btn w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition">
            <span class="flex items-center gap-3"><span>🧩</span> Tüm Araçlar (24)</span>
          </button>
        </nav>

        <div class="p-3.5 rounded-2xl bg-slate-50 dark:bg-slate-800/60 border border-slate-200/70 dark:border-slate-700/70 space-y-2.5">
          <div class="flex items-center justify-between">
            <span class="text-xs font-semibold text-slate-700 dark:text-slate-200 flex items-center gap-1.5">
              <span class="text-google-blue">☁️</span> Google One
            </span>
            <span class="text-[11px] font-medium text-slate-500">%76 Dolu</span>
          </div>
          <div class="w-full h-2 rounded-full bg-slate-200 dark:bg-slate-700 overflow-hidden flex">
            <div class="bg-google-blue h-full" style="width: 42%"></div>
            <div class="bg-google-red h-full" style="width: 18%"></div>
            <div class="bg-google-yellow h-full" style="width: 16%"></div>
          </div>
          <p class="text-[11px] text-slate-500 dark:text-slate-400">15 GB alandan <strong class="text-slate-700 dark:text-slate-200">11.4 GB</strong> kullanılıyor</p>
        </div>
      </div>

      <div class="pt-4 border-t border-slate-100 dark:border-slate-800 text-[11px] text-slate-400 flex items-center justify-between">
        <span>Bursa, Türkiye</span>
        <span id="liveDateShort">4 Ara 2026</span>
      </div>
    </aside>

    <main class="flex-1 p-4 sm:p-6 lg:p-8 pb-24 md:pb-8 space-y-6 overflow-x-hidden">
      
      <section class="flex flex-col md:flex-row md:items-center justify-between gap-4 bg-white dark:bg-google-darkCard p-5 rounded-3xl border border-slate-200/80 dark:border-slate-800 shadow-xs">
        <div>
          <div class="flex items-center gap-2 text-xs font-medium text-google-blue mb-1">
            <span>Cuma, 4 Aralık 2026</span>
            <span>•</span>
            <span>Bursa, TR</span>
          </div>
          <h2 class="font-display text-xl sm:text-2xl font-bold text-slate-900 dark:text-white">Hoş Geldiniz! Tüm Google Araçlarınız Hazır.</h2>
          <p class="text-xs sm:text-sm text-slate-500 dark:text-slate-400 mt-1">E-postalarınızı yönetin, Drive dosyalarınıza erişin, Bursa rotalarını kontrol edin veya Gemini'ye danışın.</p>
        </div>
        <div class="flex flex-wrap items-center gap-2">
          <a href="https://mail.google.com" target="_blank" rel="noopener" class="px-3 py-2 rounded-xl bg-red-50 hover:bg-red-100 dark:bg-red-950/40 text-google-red text-xs font-semibold flex items-center gap-1.5 transition">
            <span>✉️</span> Gmail
          </a>
          <a href="https://drive.google.com" target="_blank" rel="noopener" class="px-3 py-2 rounded-xl bg-blue-50 hover:bg-blue-100 dark:bg-blue-950/40 text-google-blue text-xs font-semibold flex items-center gap-1.5 transition">
            <span>📂</span> Drive
          </a>
          <a href="https://calendar.google.com" target="_blank" rel="noopener" class="px-3 py-2 rounded-xl bg-emerald-50 hover:bg-emerald-100 dark:bg-emerald-950/40 text-google-green text-xs font-semibold flex items-center gap-1.5 transition">
            <span>📅</span> Takvim
          </a>
          <a href="https://maps.google.com" target="_blank" rel="noopener" class="px-3 py-2 rounded-xl bg-amber-50 hover:bg-amber-100 dark:bg-amber-950/40 text-amber-600 dark:text-google-yellow text-xs font-semibold flex items-center gap-1.5 transition">
            <span>📍</span> Haritalar
          </a>
          <a href="https://gemini.google.com" target="_blank" rel="noopener" class="px-3 py-2 rounded-xl bg-purple-50 hover:bg-purple-100 dark:bg-purple-950/40 text-purple-600 dark:text-purple-300 text-xs font-semibold flex items-center gap-1.5 transition">
            <span>✨</span> Gemini
          </a>
        </div>
      </section>

      <div id="widgetsGrid" class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-6">

        <!-- 1. GOOGLE GEMINI -->
        <article data-widget-cat="ai" class="widget-card animate-card gemini-glow bg-white dark:bg-google-darkCard rounded-3xl border border-blue-200/80 dark:border-blue-900/50 p-5 shadow-xs flex flex-col justify-between">
          <div>
            <div class="flex items-center justify-between mb-4">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-gradient-to-tr from-blue-500 via-indigo-500 to-purple-500 text-white flex items-center justify-center shadow-sm">
                  <svg class="w-5 h-5" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2L14.8 9.2L22 12L14.8 14.8L12 22L9.2 14.8L2 12L9.2 9.2L12 2Z"/></svg>
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">Google Gemini</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Akıllı Çalışma Alanı Asistanı</p>
                </div>
              </div>
              <a href="https://gemini.google.com" target="_blank" rel="noopener" class="text-xs text-google-blue hover:underline font-medium">Tam Ekran ↗</a>
            </div>

            <div id="geminiOutput" class="bg-white/80 dark:bg-slate-900/70 rounded-2xl p-3.5 text-xs text-slate-700 dark:text-slate-200 border border-slate-200/60 dark:border-slate-800 min-h-[115px] max-h-44 overflow-y-auto leading-relaxed">
              Merhaba! Bugün <strong>3 okunmamış e-postanız</strong>, saat <strong>14:30'da bir Google Meet</strong> toplantınız ve Bursa merkezde açık bir trafik akışı var. Size nasıl yardımcı olabilirim?
            </div>

            <div class="flex flex-wrap gap-1.5 mt-3">
              <button onclick="askGemini('Günün özetini çıkar')" class="text-[11px] px-2.5 py-1 rounded-full bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-slate-600 dark:text-slate-300 transition">📋 Günü Özetle</button>
              <button onclick="askGemini('Toplantı notu taslağı oluştur')" class="text-[11px] px-2.5 py-1 rounded-full bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-slate-600 dark:text-slate-300 transition">✍️ E-posta Taslağı</button>
              <button onclick="askGemini('Bursa akşam planı öner')" class="text-[11px] px-2.5 py-1 rounded-full bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-slate-600 dark:text-slate-300 transition">🌲 Bursa Önerisi</button>
            </div>
          </div>

          <form onsubmit="handleGeminiForm(event)" class="mt-4 flex items-center gap-2">
            <input id="geminiPromptInput" type="text" placeholder="Gemini'ye bir şey sorun..." class="flex-1 bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 rounded-xl px-3 py-2 text-xs focus:outline-none focus:ring-2 focus:ring-google-blue/50" />
            <button type="submit" class="p-2 rounded-xl bg-google-blue hover:bg-blue-600 text-white transition shrink-0" title="Gönder">
              <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M5 12h14M12 5l7 7-7 7"/></svg>
            </button>
          </form>
        </article>

        <!-- 2. GMAIL -->
        <article data-widget-cat="workspace" class="widget-card animate-card bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 shadow-xs flex flex-col justify-between">
          <div>
            <div class="flex items-center justify-between mb-3">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-red-50 dark:bg-red-950/50 text-google-red flex items-center justify-center font-bold">
                  <svg class="w-5 h-5" viewBox="0 0 24 24" fill="currentColor"><path d="M20 4H4c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4.2-8 5-8-5V6l8 5 8-5v2.2z"/></svg>
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">Gmail</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Gelen Kutusu & Hızlı İleti</p>
                </div>
              </div>
              <button onclick="openComposeModal()" class="px-3 py-1.5 rounded-xl bg-google-red hover:bg-red-600 text-white text-xs font-semibold transition flex items-center gap-1">
                <span>+</span> Yaz
              </button>
            </div>

            <div class="flex gap-1 border-b border-slate-100 dark:border-slate-800 pb-2 mb-2 text-xs">
              <button onclick="filterEmails('Birincil', this)" class="email-tab active px-2.5 py-1 rounded-lg bg-red-50 dark:bg-red-950/40 text-google-red font-semibold">Birincil</button>
              <button onclick="filterEmails('Güncellemeler', this)" class="email-tab px-2.5 py-1 rounded-lg text-slate-500 hover:bg-slate-100 dark:hover:bg-slate-800">Güncellemeler</button>
              <button onclick="filterEmails('Yıldızlı', this)" class="email-tab px-2.5 py-1 rounded-lg text-slate-500 hover:bg-slate-100 dark:hover:bg-slate-800">Yıldızlı</button>
            </div>

            <div id="emailListContainer" class="space-y-2 max-h-56 overflow-y-auto pr-1"></div>
          </div>

          <div class="pt-3 mt-3 border-t border-slate-100 dark:border-slate-800 flex items-center justify-between text-xs">
            <span id="unreadCountLabel" class="text-slate-500">3 okunmamış ileti</span>
            <a href="https://mail.google.com" target="_blank" rel="noopener" class="text-google-red font-medium hover:underline">Gmail'i Aç ↗</a>
          </div>
        </article>

        <!-- 3. GOOGLE DRIVE -->
        <article data-widget-cat="workspace" class="widget-card animate-card bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 shadow-xs flex flex-col justify-between">
          <div>
            <div class="flex items-center justify-between mb-3">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-blue-50 dark:bg-blue-950/50 text-google-blue flex items-center justify-center">
                  <svg class="w-5 h-5" viewBox="0 0 24 24" fill="currentColor"><path d="M7.71 3.5 1.15 15l3.43 6 6.55-11.5L7.71 3.5zm1.72 0 6.56 11.5h6.86L16.29 3.5H9.43zm5.98 12.5H2.3l-1.15 2 2.29 4h17.12l2.29-4-1.15-2h-6.29z"/></svg>
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">Google Drive & Ofis</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Dokümanlar, E-Tablolar, Slaytlar</p>
                </div>
              </div>
              <a href="https://drive.google.com" target="_blank" rel="noopener" class="text-xs text-google-blue hover:underline font-medium">Drive ↗</a>
            </div>

            <div class="grid grid-cols-3 gap-2 mb-3">
              <button onclick="createDriveDoc('Google Dokümanlar')" class="p-2 rounded-xl bg-blue-50/70 hover:bg-blue-100 dark:bg-blue-950/30 border border-blue-100 dark:border-blue-900/40 flex flex-col items-center gap-1 transition">
                <span class="text-google-blue font-bold text-sm">📄</span>
                <span class="text-[11px] font-semibold text-slate-700 dark:text-slate-200">Doküman</span>
              </button>
              <button onclick="createDriveDoc('Google E-Tablolar')" class="p-2 rounded-xl bg-emerald-50/70 hover:bg-emerald-100 dark:bg-emerald-950/30 border border-emerald-100 dark:border-emerald-900/40 flex flex-col items-center gap-1 transition">
                <span class="text-google-green font-bold text-sm">📊</span>
                <span class="text-[11px] font-semibold text-slate-700 dark:text-slate-200">E-Tablo</span>
              </button>
              <button onclick="createDriveDoc('Google Slaytlar')" class="p-2 rounded-xl bg-amber-50/70 hover:bg-amber-100 dark:bg-amber-950/30 border border-amber-100 dark:border-amber-900/40 flex flex-col items-center gap-1 transition">
                <span class="text-google-yellow font-bold text-sm">📽️</span>
                <span class="text-[11px] font-semibold text-slate-700 dark:text-slate-200">Slayt</span>
              </button>
            </div>

            <div id="driveFilesContainer" class="space-y-2 max-h-44 overflow-y-auto pr-1"></div>
          </div>

          <div class="pt-3 mt-3 border-t border-slate-100 dark:border-slate-800 flex items-center justify-between text-xs text-slate-500">
            <span>Son senkronizasyon: Az önce</span>
            <span class="text-google-green font-medium">● Çevrimiçi</span>
          </div>
        </article>

        <!-- 4. TAKVİM & MEET -->
        <article data-widget-cat="workspace" class="widget-card animate-card bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 shadow-xs flex flex-col justify-between">
          <div>
            <div class="flex items-center justify-between mb-3">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-emerald-50 dark:bg-emerald-950/50 text-google-green flex items-center justify-center font-bold">
                  <svg class="w-5 h-5" viewBox="0 0 24 24" fill="currentColor"><path d="M19 4h-1V2h-2v2H8V2H6v2H5c-1.11 0-1.99.9-1.99 2L3 20a2 2 0 0 0 2 2h14c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 16H5V10h14v10zm0-12H5V6h14v2z"/></svg>
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">Takvim & Google Meet</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Bugünkü Programınız</p>
                </div>
              </div>
              <button onclick="openMeetModal('Anlık Toplantı Odası')" class="px-3 py-1.5 rounded-xl bg-google-green hover:bg-emerald-600 text-white text-xs font-semibold transition flex items-center gap-1">
                <span>📹</span> Yeni Meet
              </button>
            </div>

            <div class="space-y-2.5 mt-2">
              <div class="p-3 rounded-2xl bg-blue-50/70 dark:bg-blue-950/30 border border-blue-100 dark:border-blue-900/50 flex items-center justify-between gap-2">
                <div>
                  <span class="text-[11px] font-bold text-google-blue">10:30 - 11:15</span>
                  <h4 class="text-xs font-semibold text-slate-800 dark:text-slate-100">Ürün Yol Haritası Değerlendirmesi</h4>
                  <p class="text-[11px] text-slate-500">4 Katılımcı • Google Meet</p>
                </div>
                <button onclick="openMeetModal('Ürün Yol Haritası Değerlendirmesi')" class="px-2.5 py-1.5 rounded-xl bg-google-blue text-white text-[11px] font-semibold hover:bg-blue-600 transition shrink-0">Katıl</button>
              </div>

              <div class="p-3 rounded-2xl bg-emerald-50/70 dark:bg-emerald-950/30 border border-emerald-100 dark:border-emerald-900/50 flex items-center justify-between gap-2">
                <div>
                  <span class="text-[11px] font-bold text-google-green">14:30 - 15:30</span>
                  <h4 class="text-xs font-semibold text-slate-800 dark:text-slate-100">Bursa Ekip Senkronizasyonu</h4>
                  <p class="text-[11px] text-slate-500">Nilüfer Ofis & Meet</p>
                </div>
                <button onclick="openMeetModal('Bursa Ekip Senkronizasyonu')" class="px-2.5 py-1.5 rounded-xl bg-google-green text-white text-[11px] font-semibold hover:bg-emerald-600 transition shrink-0">Katıl</button>
              </div>
            </div>
          </div>

          <div class="pt-3 mt-3 border-t border-slate-100 dark:border-slate-800 flex items-center justify-between text-xs">
            <span class="text-slate-500">2 toplantı planlandı</span>
            <a href="https://calendar.google.com" target="_blank" rel="noopener" class="text-google-green font-medium hover:underline">Takvimi Aç ↗</a>
          </div>
        </article>

        <!-- 5. GOOGLE HARİTALAR (BURSA) -->
        <article data-widget-cat="explore" class="widget-card animate-card bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 shadow-xs flex flex-col justify-between">
          <div>
            <div class="flex items-center justify-between mb-3">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-amber-50 dark:bg-amber-950/50 text-amber-600 dark:text-google-yellow flex items-center justify-center">
                  <svg class="w-5 h-5" viewBox="0 0 24 24" fill="currentColor"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5a2.5 2.5 0 0 1 0-5 2.5 2.5 0 0 1 0 5z"/></svg>
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">Google Haritalar</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Bursa Bölgesi & Trafik Durumu</p>
                </div>
              </div>
              <button id="trafficToggleBtn" onclick="toggleTrafficLayer()" class="px-2.5 py-1 rounded-xl bg-emerald-50 dark:bg-emerald-950/50 text-google-green text-[11px] font-semibold border border-emerald-200 dark:border-emerald-800">
                🚦 Trafik: Açık
              </button>
            </div>

            <div class="relative rounded-2xl overflow-hidden border border-slate-200 dark:border-slate-700 bg-sky-50 dark:bg-slate-900 h-44 select-none">
              <svg viewBox="0 0 400 200" class="w-full h-full">
                <path d="M0,0 L160,0 Q130,45 90,55 L0,65 Z" class="fill-blue-200/70 dark:fill-blue-950/80" />
                <text x="22" y="28" class="fill-blue-700 dark:fill-blue-400 text-[9px] font-semibold">Marmara Denizi</text>
                <path d="M170,200 Q230,130 330,145 L400,200 Z" class="fill-emerald-200/70 dark:fill-emerald-950/70" />
                <text x="245" y="182" class="fill-emerald-800 dark:fill-emerald-400 text-[9px] font-semibold">Uludağ Milli Parkı</text>
                <path id="mainHighway" d="M40,120 Q160,105 260,115 T380,95" fill="none" stroke="#34A853" stroke-width="5" stroke-linecap="round" />
                <path d="M195,112 L225,165" fill="none" stroke="#FBBC05" stroke-width="3.5" stroke-linecap="round" />
                <path d="M140,110 L95,52" fill="none" stroke="#4285F4" stroke-width="3" stroke-dasharray="4 3" />

                <g class="cursor-pointer" onclick="selectBursaPlace('Nilüfer İş Merkezi', '12 dk • D200 Üzerinden Akıcı', '3.8 km')">
                  <circle cx="135" cy="110" r="8" fill="#4285F4" fill-opacity="0.25" />
                  <circle cx="135" cy="110" r="4.5" fill="#4285F4" stroke="#fff" stroke-width="1.5" />
                  <text x="115" y="97" class="fill-slate-800 dark:fill-slate-200 text-[10px] font-bold">Nilüfer</text>
                </g>

                <g class="cursor-pointer" onclick="selectBursaPlace('Osmangazi & Koza Han', '18 dk • Merkez Güzergahı', '7.2 km')">
                  <circle cx="215" cy="113" r="9" fill="#EA4335" fill-opacity="0.25" />
                  <circle cx="215" cy="113" r="5" fill="#EA4335" stroke="#fff" stroke-width="1.5" />
                  <text x="195" y="99" class="fill-slate-800 dark:fill-slate-200 text-[10px] font-bold">Osmangazi</text>
                </g>

                <g class="cursor-pointer" onclick="selectBursaPlace('Mudanya Sahil', '26 dk • Mudanya Yolu', '21 km')">
                  <circle cx="95" cy="52" r="7" fill="#FBBC05" fill-opacity="0.3" />
                  <circle cx="95" cy="52" r="4" fill="#F59E0B" stroke="#fff" stroke-width="1.5" />
                  <text x="72" y="42" class="fill-slate-800 dark:fill-slate-200 text-[10px] font-bold">Mudanya</text>
                </g>

                <g class="cursor-pointer" onclick="selectBursaPlace('Uludağ Zirve / Teleferik', '42 dk • Dağ Yolu', '32 km')">
                  <circle cx="235" cy="160" r="7" fill="#34A853" fill-opacity="0.3" />
                  <circle cx="235" cy="160" r="4.5" fill="#34A853" stroke="#fff" stroke-width="1.5" />
                  <text x="245" y="163" class="fill-slate-800 dark:fill-slate-200 text-[10px] font-bold">Uludağ</text>
                </g>
              </svg>

              <div class="absolute bottom-2 left-2 right-2 bg-white/95 dark:bg-slate-800/95 backdrop-blur-xs rounded-xl px-3 py-2 shadow-sm border border-slate-200/70 dark:border-slate-700 flex items-center justify-between">
                <div>
                  <p id="selectedPlaceName" class="text-xs font-bold text-slate-800 dark:text-white">Osmangazi & Koza Han</p>
                  <p id="selectedPlaceMeta" class="text-[11px] text-slate-500 dark:text-slate-400">18 dk • Merkez Güzergahı (7.2 km)</p>
                </div>
                <a id="openMapsLink" href="https://www.google.com/maps/search/?api=1&query=Bursa" target="_blank" rel="noopener" class="px-2.5 py-1 rounded-lg bg-google-blue text-white text-[11px] font-semibold hover:bg-blue-600 transition">Rota ↗</a>
              </div>
            </div>
          </div>

          <div class="pt-3 mt-3 border-t border-slate-100 dark:border-slate-800 flex items-center justify-between text-xs text-slate-500">
            <span>Harita pinlerine tıklayın</span>
            <span class="text-google-green font-medium">Akıcı Trafik</span>
          </div>
        </article>

        <!-- 6. GOOGLE KEEP -->
        <article data-widget-cat="workspace" class="widget-card animate-card bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 shadow-xs flex flex-col justify-between">
          <div>
            <div class="flex items-center justify-between mb-3">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-yellow-50 dark:bg-yellow-950/50 text-amber-500 flex items-center justify-center">
                  <svg class="w-5 h-5" viewBox="0 0 24 24" fill="currentColor"><path d="M9 21c0 .55.45 1 1 1h4c.55 0 1-.45 1-1v-1H9v1zm3-19C8.14 2 5 5.14 5 9c0 2.38 1.19 4.47 3 5.74V17c0 .55.45 1 1 1h6c.55 0 1-.45 1-1v-2.26c1.81-1.27 3-3.36 3-5.74 0-3.86-3.14-7-7-7z"/></svg>
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">Google Keep</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Hızlı Notlar & Yapılacaklar</p>
                </div>
              </div>
              <a href="https://keep.google.com" target="_blank" rel="noopener" class="text-xs text-amber-600 dark:text-google-yellow hover:underline font-medium">Keep ↗</a>
            </div>

            <form onsubmit="addKeepNote(event)" class="flex gap-2 mb-3">
              <input id="keepNoteInput" type="text" placeholder="Hızlı bir not alın..." class="flex-1 bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl px-3 py-2 text-xs focus:outline-none focus:ring-2 focus:ring-amber-400/60" />
              <button type="submit" class="px-3 py-2 rounded-xl bg-amber-400 hover:bg-amber-500 text-slate-900 font-semibold text-xs transition shrink-0">Ekle</button>
            </form>

            <div id="keepNotesContainer" class="grid grid-cols-1 sm:grid-cols-2 gap-2 max-h-44 overflow-y-auto pr-1"></div>
          </div>

          <div class="pt-3 mt-3 border-t border-slate-100 dark:border-slate-800 flex items-center justify-between text-xs text-slate-500">
            <span id="keepCountLabel">4 aktif not</span>
            <span>Otomatik kaydedilir</span>
          </div>
        </article>

        <!-- 7. GOOGLE ÇEVİRİ -->
        <article data-widget-cat="ai" class="widget-card animate-card bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 shadow-xs flex flex-col justify-between">
          <div>
            <div class="flex items-center justify-between mb-3">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-indigo-50 dark:bg-indigo-950/50 text-indigo-600 dark:text-indigo-400 flex items-center justify-center font-bold text-sm">
                  G文
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">Google Çeviri</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Anlık Çok Dilli Çevirmen</p>
                </div>
              </div>
              <a href="https://translate.google.com" target="_blank" rel="noopener" class="text-xs text-indigo-600 dark:text-indigo-400 hover:underline font-medium">Çeviri ↗</a>
            </div>

            <div class="flex items-center justify-between gap-2 bg-slate-50 dark:bg-slate-800/80 p-1.5 rounded-xl border border-slate-200/70 dark:border-slate-700 mb-2.5">
              <select id="sourceLang" onchange="runInstantTranslate()" class="bg-transparent text-xs font-semibold text-slate-700 dark:text-slate-200 px-2 py-1 focus:outline-none">
                <option value="tr" selected>Türkçe</option>
                <option value="en">İngilizce</option>
                <option value="de">Almanca</option>
              </select>
              <button onclick="swapLanguages()" title="Dilleri Değiştir" class="p-1.5 rounded-lg hover:bg-white dark:hover:bg-slate-700 text-slate-500 transition">⇄</button>
              <select id="targetLang" onchange="runInstantTranslate()" class="bg-transparent text-xs font-semibold text-google-blue px-2 py-1 focus:outline-none">
                <option value="en" selected>İngilizce</option>
                <option value="tr">Türkçe</option>
                <option value="de">Almanca</option>
                <option value="es">İspanyolca</option>
              </select>
            </div>

            <div class="space-y-2">
              <textarea id="translateInput" oninput="runInstantTranslate()" rows="2" placeholder="Çevrilecek metni yazın..." class="w-full bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 rounded-xl p-2.5 text-xs focus:outline-none focus:ring-2 focus:ring-google-blue/40 resize-none">Merhaba, tüm Google araçları tek panelde birleşti!</textarea>
              <div class="bg-blue-50/70 dark:bg-blue-950/30 border border-blue-100 dark:border-blue-900/40 rounded-xl p-2.5 flex items-start justify-between gap-2">
                <p id="translateOutput" class="text-xs font-medium text-slate-800 dark:text-slate-100 leading-relaxed">Hello, all Google tools are combined in a single dashboard!</p>
                <button onclick="copyTranslation()" title="Çeviriyi Kopyala" class="p-1.5 rounded-lg hover:bg-white dark:hover:bg-slate-800 text-google-blue shrink-0 text-xs">📋</button>
              </div>
            </div>
          </div>

          <div class="pt-3 mt-3 border-t border-slate-100 dark:border-slate-800 flex items-center justify-between text-xs text-slate-500">
            <span>130+ dil desteği</span>
            <button onclick="openGoogleTranslateTab()" class="text-google-blue font-medium hover:underline">Google Çeviri'de Aç ↗</button>
          </div>
        </article>

        <!-- 8. YOUTUBE & HABERLER -->
        <article data-widget-cat="explore" class="widget-card animate-card bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 shadow-xs flex flex-col justify-between md:col-span-2">
          <div>
            <div class="flex flex-wrap items-center justify-between gap-2 mb-4">
              <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded-2xl bg-red-50 dark:bg-red-950/50 text-red-600 flex items-center justify-center">
                  <svg class="w-5 h-5" viewBox="0 0 24 24" fill="currentColor"><path d="M23.5 6.2a3 3 0 0 0-2.1-2.1C19.5 3.5 12 3.5 12 3.5s-7.5 0-9.4.6A3 3 0 0 0 .5 6.2 31.4 31.4 0 0 0 0 12a31.4 31.4 0 0 0 .5 5.8 3 3 0 0 0 2.1 2.1c1.9.6 9.4.6 9.4.6s7.5 0 9.4-.6a3 3 0 0 0 2.1-2.1A31.4 31.4 0 0 0 24 12a31.4 31.4 0 0 0-.5-5.8zM9.6 15.6V8.4l6.3 3.6-6.3 3.6z"/></svg>
                </div>
                <div>
                  <h3 class="font-display font-bold text-base text-slate-900 dark:text-white">YouTube & Google Haberler</h3>
                  <p class="text-[11px] text-slate-500 dark:text-slate-400">Teknoloji, Yapay Zeka ve Gündem</p>
                </div>
              </div>
              <div class="flex items-center gap-2">
                <a href="https://www.youtube.com" target="_blank" rel="noopener" class="px-3 py-1.5 rounded-xl bg-red-600 hover:bg-red-700 text-white text-xs font-semibold transition">YouTube ↗</a>
                <a href="https://news.google.com" target="_blank" rel="noopener" class="px-3 py-1.5 rounded-xl bg-slate-100 hover:bg-slate-200 dark:bg-slate-800 text-slate-700 dark:text-slate-200 text-xs font-semibold transition">Haberler ↗</a>
              </div>
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
              <div onclick="openVideoModal('Google Gemini & Workspace Yenilikleri', 'Google Developers Türkiye', '14:28')" class="group cursor-pointer rounded-2xl border border-slate-200/70 dark:border-slate-800 overflow-hidden bg-slate-50 dark:bg-slate-900/60 hover:shadow-md transition">
                <div class="relative h-28 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 flex items-center justify-center">
                  <div class="w-10 h-10 rounded-full bg-white/90 text-red-600 flex items-center justify-center shadow-lg group-hover:scale-110 transition">▶</div>
                  <span class="absolute bottom-2 right-2 bg-black/75 text-white text-[10px] px-1.5 py-0.5 rounded-md font-medium">14:28</span>
                </div>
                <div class="p-3">
                  <span class="text-[10px] font-bold uppercase text-google-blue">YouTube • Teknoloji</span>
                  <h4 class="text-xs font-semibold text-slate-800 dark:text-slate-100 mt-0.5">Google Gemini & Workspace ile Günlük İş Akışını Otomatize Etme</h4>
                </div>
              </div>

              <div onclick="openVideoModal('Bursa Uludağ & Tarihi Çarşılar 4K Gezi Rehberi', 'Keşfet Türkiye', '19:05')" class="group cursor-pointer rounded-2xl border border-slate-200/70 dark:border-slate-800 overflow-hidden bg-slate-50 dark:bg-slate-900/60 hover:shadow-md transition">
                <div class="relative h-28 bg-gradient-to-br from-emerald-600 via-teal-600 to-cyan-700 flex items-center justify-center">
                  <div class="w-10 h-10 rounded-full bg-white/90 text-red-600 flex items-center justify-center shadow-lg group-hover:scale-110 transition">▶</div>
                  <span class="absolute bottom-2 right-2 bg-black/75 text-white text-[10px] px-1.5 py-0.5 rounded-md font-medium">19:05</span>
                </div>
                <div class="p-3">
                  <span class="text-[10px] font-bold uppercase text-google-green">YouTube • Seyahat</span>
                  <h4 class="text-xs font-semibold text-slate-800 dark:text-slate-100 mt-0.5">Bursa Uludağ ve Koza Han: Google Haritalar ile Adım Adım Rota</h4>
                </div>
              </div>
            </div>
          </div>
        </article>

      </div>

      <!-- TÜM GOOGLE ARAÇLARI KATALOĞU (24 ARAÇ) -->
      <section id="directorySection" class="bg-white dark:bg-google-darkCard rounded-3xl border border-slate-200/80 dark:border-slate-800 p-5 sm:p-6 shadow-xs">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-4 border-b border-slate-100 dark:border-slate-800">
          <div>
            <h3 class="font-display font-bold text-lg text-slate-900 dark:text-white flex items-center gap-2">
              <span>🧩</span> Tüm Google Ekosistemi Araçları
            </h3>
            <p class="text-xs text-slate-500 dark:text-slate-400 mt-0.5">Tek tıkla tüm resmi Google servislerine erişin.</p>
          </div>
          <div class="flex flex-wrap gap-1.5" id="dirFilterGroup">
            <button onclick="filterDirectory('all', this)" class="dir-filter active px-3 py-1.5 rounded-xl text-xs font-semibold bg-google-blue text-white transition">Tümü (24)</button>
            <button onclick="filterDirectory('Workspace', this)" class="dir-filter px-3 py-1.5 rounded-xl text-xs font-medium bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition">Workspace</button>
            <button onclick="filterDirectory('Medya & Keşif', this)" class="dir-filter px-3 py-1.5 rounded-xl text-xs font-medium bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition">Medya & Keşif</button>
            <button onclick="filterDirectory('AI & Geliştirici', this)" class="dir-filter px-3 py-1.5 rounded-xl text-xs font-medium bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition">AI & Geliştirici</button>
          </div>
        </div>

        <div id="allToolsDirectoryGrid" class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-3.5 pt-5"></div>
      </section>

    </main>
  </div>

  <!-- iPhone Alt Navigasyon Çubuğu -->
  <nav class="md:hidden fixed bottom-0 left-0 right-0 z-40 bg-white/95 dark:bg-slate-900/95 backdrop-blur-xl border-t border-slate-200/80 dark:border-slate-800 px-2 pt-1.5 ios-safe-bottom flex items-center justify-around">
    <button data-cat="all" onclick="switchCategory('all')" class="ios-tab-btn flex flex-col items-center gap-0.5 py-1 px-2.5 rounded-xl text-google-blue font-semibold text-[10px]">
      <span class="text-base">🏠</span>
      <span>Ana Ekran</span>
    </button>
    <button data-cat="workspace" onclick="switchCategory('workspace')" class="ios-tab-btn flex flex-col items-center gap-0.5 py-1 px-2.5 rounded-xl text-slate-500 dark:text-slate-400 font-medium text-[10px]">
      <span class="text-base">📁</span>
      <span>Workspace</span>
    </button>
    <button data-cat="ai" onclick="switchCategory('ai')" class="ios-tab-btn flex flex-col items-center gap-0.5 py-1 px-2.5 rounded-xl text-slate-500 dark:text-slate-400 font-medium text-[10px]">
      <span class="text-base">✨</span>
      <span>Gemini</span>
    </button>
    <button data-cat="explore" onclick="switchCategory('explore')" class="ios-tab-btn flex flex-col items-center gap-0.5 py-1 px-2.5 rounded-xl text-slate-500 dark:text-slate-400 font-medium text-[10px]">
      <span class="text-base">🗺️</span>
      <span>Harita</span>
    </button>
    <button data-cat="directory" onclick="switchCategory('directory')" class="ios-tab-btn flex flex-col items-center gap-0.5 py-1 px-2.5 rounded-xl text-slate-500 dark:text-slate-400 font-medium text-[10px]">
      <span class="text-base">🧩</span>
      <span>Tümü</span>
    </button>
  </nav>

  <!-- MODALLAR -->
  <div id="composeModal" class="hidden fixed inset-0 bg-slate-900/60 backdrop-blur-xs z-50 flex items-center justify-center p-4">
    <div class="bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 rounded-3xl w-full max-w-lg shadow-2xl overflow-hidden animate-card">
      <div class="px-5 py-3.5 bg-slate-50 dark:bg-slate-800 border-b border-slate-200 dark:border-slate-700 flex items-center justify-between">
        <span class="font-display font-bold text-sm text-slate-800 dark:text-white">✉️ Yeni Gmail İletisi</span>
        <button onclick="closeModal('composeModal')" class="text-slate-400 hover:text-slate-600 text-lg">✕</button>
      </div>
      <form onsubmit="sendNewEmail(event)" class="p-5 space-y-3">
        <div>
          <label class="text-[11px] font-semibold text-slate-500 uppercase">Alıcı</label>
          <input id="emailToInput" type="email" required placeholder="ornek@gmail.com" class="w-full mt-1 bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl px-3 py-2 text-xs" />
        </div>
        <div>
          <label class="text-[11px] font-semibold text-slate-500 uppercase">Konu</label>
          <input id="emailSubjectInput" type="text" required placeholder="İleti konusu..." class="w-full mt-1 bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl px-3 py-2 text-xs" />
        </div>
        <div>
          <label class="text-[11px] font-semibold text-slate-500 uppercase">Mesaj</label>
          <textarea id="emailBodyInput" rows="4" required placeholder="İletinizi buraya yazın..." class="w-full mt-1 bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-xl p-3 text-xs"></textarea>
        </div>
        <div class="flex items-center justify-end gap-2 pt-2">
          <button type="button" onclick="closeModal('composeModal')" class="px-4 py-2 rounded-xl text-xs font-medium text-slate-600">İptal</button>
          <button type="submit" class="px-5 py-2 rounded-xl bg-google-blue text-white text-xs font-semibold">Gönder</button>
        </div>
      </form>
    </div>
  </div>

  <div id="meetModal" class="hidden fixed inset-0 bg-slate-900/70 backdrop-blur-xs z-50 flex items-center justify-center p-4">
    <div class="bg-slate-900 text-white border border-slate-700 rounded-3xl w-full max-w-lg shadow-2xl overflow-hidden animate-card">
      <div class="px-5 py-3.5 border-b border-slate-800 flex items-center justify-between">
        <div class="flex items-center gap-2">
          <span class="w-2.5 h-2.5 rounded-full bg-google-green animate-pulse"></span>
          <span id="meetRoomTitle" class="font-display font-bold text-sm">Google Meet Odası</span>
        </div>
        <button onclick="closeModal('meetModal')" class="text-slate-400 hover:text-white text-lg">✕</button>
      </div>
      <div class="p-6 flex flex-col items-center text-center space-y-4">
        <div class="w-full h-44 rounded-2xl bg-slate-800 border border-slate-700 flex flex-col items-center justify-center">
          <div class="w-16 h-16 rounded-full bg-gradient-to-tr from-google-blue to-google-green flex items-center justify-center text-xl font-bold shadow-lg">TR</div>
          <p class="text-xs text-slate-300 mt-3 font-medium">Kamera ve Mikrofon Hazır</p>
          <span id="meetStatusBadge" class="mt-1 text-[11px] px-2.5 py-0.5 rounded-full bg-emerald-500/20 text-emerald-300">Ses Açık • HD Video</span>
        </div>
        <div class="flex items-center gap-3">
          <button id="micToggleBtn" onclick="toggleMeetControl('mic')" class="px-4 py-2.5 rounded-full bg-slate-800 text-xs font-semibold border border-slate-700">🎙️ Mikrofon Açık</button>
          <button id="camToggleBtn" onclick="toggleMeetControl('cam')" class="px-4 py-2.5 rounded-full bg-slate-800 text-xs font-semibold border border-slate-700">📷 Kamera Açık</button>
          <a href="https://meet.google.com/new" target="_blank" rel="noopener" class="px-4 py-2.5 rounded-full bg-google-green text-white text-xs font-semibold">Meet Başlat ↗</a>
        </div>
      </div>
    </div>
  </div>

  <div id="videoModal" class="hidden fixed inset-0 bg-slate-900/75 backdrop-blur-xs z-50 flex items-center justify-center p-4">
    <div class="bg-slate-900 text-white border border-slate-700 rounded-3xl w-full max-w-xl shadow-2xl overflow-hidden animate-card">
      <div class="px-5 py-3.5 border-b border-slate-800 flex items-center justify-between">
        <span class="font-display font-bold text-sm text-red-400">▶ YouTube Hızlı Önizleme</span>
        <button onclick="closeModal('videoModal')" class="text-slate-400 hover:text-white text-lg">✕</button>
      </div>
      <div class="p-5 space-y-4">
        <div class="w-full h-52 rounded-2xl bg-gradient-to-br from-slate-800 via-indigo-950 to-slate-900 border border-slate-700 flex flex-col items-center justify-center p-4 text-center">
          <div class="w-14 h-14 rounded-full bg-red-600 text-white flex items-center justify-center text-xl shadow-xl mb-3">▶</div>
          <h4 id="videoModalTitle" class="font-bold text-sm sm:text-base">Video Başlığı</h4>
          <p id="videoModalMeta" class="text-xs text-slate-400 mt-1">Kanal • Süre</p>
        </div>
        <div class="flex items-center justify-between">
          <span class="text-xs text-slate-400">YouTube'da izlemek için:</span>
          <a id="youtubeExternalLink" href="https://www.youtube.com" target="_blank" rel="noopener" class="px-4 py-2 rounded-xl bg-red-600 text-white text-xs font-semibold">YouTube'da İzle ↗</a>
        </div>
      </div>
    </div>
  </div>

  <div id="toastContainer" class="fixed bottom-16 right-4 z-[110] flex flex-col gap-2 pointer-events-none"></div>

  <script>
    const googleTools = [
      { name: 'Google Arama', desc: 'Dünyanın en kapsamlı web ve bilgi arama motoru', cat: 'Medya & Keşif', icon: '🔍', url: 'https://www.google.com' },
      { name: 'Google Gemini', desc: 'Yeni nesil üretken yapay zeka asistanı', cat: 'AI & Geliştirici', icon: '✨', url: 'https://gemini.google.com' },
      { name: 'Gmail', desc: 'Akıllı, güvenli ve hızlı e-posta yönetimi', cat: 'Workspace', icon: '✉️', url: 'https://mail.google.com' },
      { name: 'Google Drive', desc: 'Bulut depolama ve dosya senkronizasyonu', cat: 'Workspace', icon: '📂', url: 'https://drive.google.com' },
      { name: 'Google Haritalar', desc: 'Navigasyon, canlı trafik ve mekan keşfi', cat: 'Medya & Keşif', icon: '📍', url: 'https://maps.google.com' },
      { name: 'YouTube', desc: 'Video platformu, canlı yayınlar ve eğitim içerikleri', cat: 'Medya & Keşif', icon: '▶️', url: 'https://www.youtube.com' },
      { name: 'Google Takvim', desc: 'Toplantı planlama ve akıllı zaman yönetimi', cat: 'Workspace', icon: '📅', url: 'https://calendar.google.com' },
      { name: 'Google Meet', desc: 'Yüksek çözünürlüklü görüntülü toplantılar', cat: 'Workspace', icon: '📹', url: 'https://meet.google.com' },
      { name: 'Google Dokümanlar', desc: 'Gerçek zamanlı ortak metin belgesi düzenleme', cat: 'Workspace', icon: '📄', url: 'https://docs.google.com' },
      { name: 'Google E-Tablolar', desc: 'Veri analizi, formüller ve dinamik tablolar', cat: 'Workspace', icon: '📊', url: 'https://sheets.google.com' },
      { name: 'Google Slaytlar', desc: 'Etkileyici sunumlar ve ekip tasarımları', cat: 'Workspace', icon: '📽️', url: 'https://slides.google.com' },
      { name: 'Google Keep', desc: 'Hızlı notlar, listeler ve sesli hatırlatıcılar', cat: 'Workspace', icon: '💡', url: 'https://keep.google.com' },
      { name: 'Google Çeviri', desc: '130+ dilde anlık metin ve belge çevirisi', cat: 'AI & Geliştirici', icon: '🌐', url: 'https://translate.google.com' },
      { name: 'Google Fotoğraflar', desc: 'Akıllı albümler ve sınırsız anı yedekleme', cat: 'Medya & Keşif', icon: '🖼️', url: 'https://photos.google.com' },
      { name: 'Google Haberler', desc: 'Kişiselleştirilmiş güncel dünya ve Türkiye haberleri', cat: 'Medya & Keşif', icon: '📰', url: 'https://news.google.com' },
      { name: 'Google Formlar', desc: 'Hızlı anketler, testler ve veri toplama formları', cat: 'Workspace', icon: '📝', url: 'https://forms.google.com' },
      { name: 'Google Akademik', desc: 'Bilimsel makaleler, tezler ve akademik kaynaklar', cat: 'AI & Geliştirici', icon: '🎓', url: 'https://scholar.google.com' },
      { name: 'Google Uçuşlar', desc: 'En uygun uçak bileti ve seyahat planlayıcı', cat: 'Medya & Keşif', icon: '✈️', url: 'https://www.google.com/travel/flights' },
      { name: 'Google Colab', desc: 'Bulut tabanlı Python ve makine öğrenmesi ortamı', cat: 'AI & Geliştirici', icon: '📓', url: 'https://colab.research.google.com' },
      { name: 'Google Cloud', desc: 'Kurumsal bulut altyapısı ve yapay zeka APIleri', cat: 'AI & Geliştirici', icon: '☁️', url: 'https://cloud.google.com' },
      { name: 'Google Analytics', desc: 'Web ve mobil uygulama trafik analizleri', cat: 'AI & Geliştirici', icon: '📈', url: 'https://analytics.google.com' },
      { name: 'Google Play', desc: 'Android uygulamaları, oyunlar ve dijital içerikler', cat: 'Medya & Keşif', icon: '🛍️', url: 'https://play.google.com' },
      { name: 'Google Sites', desc: 'Kod yazmadan hızlı ekip ve proje web siteleri', cat: 'Workspace', icon: '🖥️', url: 'https://sites.google.com' },
      { name: 'Google Contacts', desc: 'Tüm cihazlarla senkronize kişi rehberi', cat: 'Workspace', icon: '👤', url: 'https://contacts.google.com' }
    ];

    let emails = JSON.parse(localStorage.getItem('ghub_emails')) || [
      { id: 1, sender: 'Google Workspace Ekibi', subject: 'Aralık 2026 Güvenlik ve Gemini Özeti', snippet: 'Hesabınız için yeni yapay zeka kısayolları etkinleştirildi...', time: '00:15', category: 'Birincil', unread: true, starred: true },
      { id: 2, sender: 'Ahmet Yılmaz', subject: 'Bursa Proje Sunumu Revizyonu', snippet: 'Merhaba, Slaytlar üzerindeki son tabloyu güncelledim...', time: 'Dün', category: 'Birincil', unread: true, starred: false },
      { id: 3, sender: 'Google Cloud Bilgilendirme', subject: 'Aylık Kullanım Raporunuz Hazır', snippet: 'Tüm servisleriniz %99.98 çalışma süresi ile sorunsuz...', time: '2 Ara', category: 'Güncellemeler', unread: true, starred: false },
      { id: 4, sender: 'Selin Demir', subject: 'Yarınki 14:30 Meet Toplantısı Hakkında', snippet: 'Gündem maddelerini Google Dokümanlar dosyasına ekledim.', time: '1 Ara', category: 'Birincil', unread: false, starred: true }
    ];

    let driveFiles = JSON.parse(localStorage.getItem('ghub_drive')) || [
      { id: 101, name: '2026_Q4_Strateji_Plani.docx', type: 'Google Dokümanlar', icon: '📄', updated: '18 dk önce', url: 'https://docs.google.com' },
      { id: 102, name: 'Bursa_Operasyon_Butcesi.xlsx', type: 'Google E-Tablolar', icon: '📊', updated: '2 saat önce', url: 'https://sheets.google.com' },
      { id: 103, name: 'Yatirimci_Sunumu_v3.pptx', type: 'Google Slaytlar', icon: '📽️', updated: 'Dün', url: 'https://slides.google.com' }
    ];

    let keepNotes = JSON.parse(localStorage.getItem('ghub_keep')) || [
      { id: 201, text: '14:30 Meet öncesi sunum notlarını gözden geçir', color: 'bg-amber-50 dark:bg-amber-950/40 border-amber-200 dark:border-amber-800/60', done: false },
      { id: 202, text: 'Uludağ hafta sonu rotası için Haritalar listesi oluştur', color: 'bg-emerald-50 dark:bg-emerald-950/40 border-emerald-200 dark:border-emerald-800/60', done: false },
      { id: 203, text: 'Drive yedekleme klasörünü düzenle', color: 'bg-blue-50 dark:bg-blue-950/40 border-blue-200 dark:border-blue-800/60', done: true },
      { id: 204, text: 'Yeni proje ekibine davet e-postası gönder', color: 'bg-rose-50 dark:bg-rose-950/40 border-rose-200 dark:border-rose-800/60', done: false }
    ];

    let currentEmailTab = 'Birincil';
    let currentDirFilter = 'all';
    let trafficEnabled = true;
    let meetState = { mic: true, cam: true };

    document.addEventListener('DOMContentLoaded', () => {
      initTheme();
      renderWaffleMenu();
      renderDirectory('');
      renderEmails();
      renderDriveFiles();
      renderKeepNotes();
      runInstantTranslate();
      setupEventListeners();
    });

    function initTheme() {
      const savedTheme = localStorage.getItem('ghub_theme');
      if (savedTheme === 'dark') document.documentElement.classList.add('dark');
      const themeBtn = document.getElementById('themeToggleBtn');
      if (themeBtn) {
        themeBtn.addEventListener('click', () => {
          const isDark = document.documentElement.classList.toggle('dark');
          localStorage.setItem('ghub_theme', isDark ? 'dark' : 'light');
        });
      }
    }

    function renderWaffleMenu() {
      const grid = document.getElementById('waffleGrid');
      if (!grid) return;
      grid.innerHTML = googleTools.map(tool => `
        <a href="${tool.url}" target="_blank" rel="noopener" class="flex flex-col items-center justify-center p-2.5 rounded-2xl hover:bg-slate-100 dark:hover:bg-slate-800 transition text-center">
          <span class="text-2xl mb-1">${tool.icon}</span>
          <span class="text-[11px] font-medium text-slate-700 dark:text-slate-200 line-clamp-1">${tool.name.replace('Google ', '')}</span>
        </a>
      `).join('');
    }

    function renderDirectory(searchQuery = '') {
      const grid = document.getElementById('allToolsDirectoryGrid');
      if (!grid) return;
      const filtered = googleTools.filter(tool => {
        const matchesCat = currentDirFilter === 'all' || tool.cat === currentDirFilter;
        const matchesQuery = !searchQuery ||
          tool.name.toLowerCase().includes(searchQuery) ||
          tool.desc.toLowerCase().includes(searchQuery) ||
          tool.cat.toLowerCase().includes(searchQuery);
        return matchesCat && matchesQuery;
      });
      grid.innerHTML = filtered.map(tool => `
        <a href="${tool.url}" target="_blank" rel="noopener" class="group p-4 rounded-2xl bg-slate-50/80 dark:bg-slate-800/60 hover:bg-white dark:hover:bg-slate-800 border border-slate-200/70 dark:border-slate-700/70 transition flex items-start gap-3">
          <div class="w-10 h-10 rounded-xl bg-white dark:bg-slate-900 border border-slate-200/70 dark:border-slate-700 flex items-center justify-center text-lg shrink-0">${tool.icon}</div>
          <div class="min-w-0 flex-1">
            <div class="flex items-center justify-between gap-1">
              <h4 class="text-xs font-bold text-slate-800 dark:text-white truncate">${tool.name}</h4>
              <span class="text-[10px] text-slate-400">↗</span>
            </div>
            <p class="text-[11px] text-slate-500 dark:text-slate-400 mt-0.5 line-clamp-2">${tool.desc}</p>
            <span class="inline-block mt-2 text-[10px] font-medium px-2 py-0.5 rounded-md bg-slate-200/60 dark:bg-slate-700/70 text-slate-600 dark:text-slate-300">${tool.cat}</span>
          </div>
        </a>
      `).join('');
    }

    function filterDirectory(cat, btnEl) {
      currentDirFilter = cat;
      document.querySelectorAll('.dir-filter').forEach(btn => {
        btn.className = 'dir-filter px-3 py-1.5 rounded-xl text-xs font-medium bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition';
      });
      if (btnEl) btnEl.className = 'dir-filter active px-3 py-1.5 rounded-xl text-xs font-semibold bg-google-blue text-white transition';
      renderDirectory((document.getElementById('omniSearchInput')?.value || '').trim().toLowerCase());
    }

    function renderEmails() {
      const container = document.getElementById('emailListContainer');
      const unreadLabel = document.getElementById('unreadCountLabel');
      if (!container) return;
      const filtered = emails.filter(mail => currentEmailTab === 'Yıldızlı' ? mail.starred : mail.category === currentEmailTab);
      if (unreadLabel) unreadLabel.textContent = `${emails.filter(m => m.unread).length} okunmamış ileti`;
      container.innerHTML = filtered.map(mail => `
        <div onclick="toggleEmailRead(${mail.id})" class="cursor-pointer p-2.5 rounded-2xl border ${mail.unread ? 'bg-red-50/40 dark:bg-red-950/20 border-red-100 dark:border-red-900/40' : 'bg-slate-50/60 dark:bg-slate-800/40 border-slate-200/50 dark:border-slate-800'} flex items-start justify-between gap-2">
          <div class="min-w-0 flex-1">
            <div class="flex items-center gap-1.5">
              ${mail.unread ? '<span class="w-1.5 h-1.5 rounded-full bg-google-red shrink-0"></span>' : ''}
              <span class="text-xs font-bold text-slate-900 dark:text-white truncate">${mail.sender}</span>
            </div>
            <p class="text-xs text-slate-800 dark:text-slate-200 truncate mt-0.5">${mail.subject}</p>
            <p class="text-[11px] text-slate-400 truncate">${mail.snippet}</p>
          </div>
          <div class="flex flex-col items-end gap-1 shrink-0">
            <span class="text-[10px] text-slate-400">${mail.time}</span>
            <button onclick="toggleEmailStar(${mail.id}, event)" class="text-xs ${mail.starred ? 'text-amber-400' : 'text-slate-300'}">★</button>
          </div>
        </div>
      `).join('');
    }

    function filterEmails(tabName, btnEl) {
      currentEmailTab = tabName;
      document.querySelectorAll('.email-tab').forEach(btn => { btn.className = 'email-tab px-2.5 py-1 rounded-lg text-slate-500'; });
      if (btnEl) btnEl.className = 'email-tab active px-2.5 py-1 rounded-lg bg-red-50 dark:bg-red-950/40 text-google-red font-semibold';
      renderEmails();
    }

    function toggleEmailStar(id, e) {
      e.stopPropagation();
      emails = emails.map(m => m.id === id ? { ...m, starred: !m.starred } : m);
      localStorage.setItem('ghub_emails', JSON.stringify(emails));
      renderEmails();
    }

    function toggleEmailRead(id) {
      emails = emails.map(m => m.id === id ? { ...m, unread: !m.unread } : m);
      localStorage.setItem('ghub_emails', JSON.stringify(emails));
      renderEmails();
    }

    function openComposeModal() { document.getElementById('composeModal').classList.remove('hidden'); }

    function sendNewEmail(e) {
      e.preventDefault();
      emails.unshift({
        id: Date.now(),
        sender: `Kime: ${document.getElementById('emailToInput').value.trim()}`,
        subject: document.getElementById('emailSubjectInput').value.trim(),
        snippet: document.getElementById('emailBodyInput').value.trim(),
        time: 'Şimdi', category: 'Birincil', unread: false, starred: false
      });
      localStorage.setItem('ghub_emails', JSON.stringify(emails));
      renderEmails();
      e.target.reset();
      closeModal('composeModal');
      showToast('Gmail iletiniz gönderildi!', 'success');
    }

    function renderDriveFiles() {
      const container = document.getElementById('driveFilesContainer');
      if (!container) return;
      container.innerHTML = driveFiles.map(file => `
        <a href="${file.url}" target="_blank" rel="noopener" class="p-2.5 rounded-xl bg-slate-50/80 dark:bg-slate-800/50 border border-slate-200/60 dark:border-slate-700/60 flex items-center justify-between gap-2">
          <div class="flex items-center gap-2.5 min-w-0">
            <span class="text-base shrink-0">${file.icon}</span>
            <div class="min-w-0">
              <p class="text-xs font-semibold text-slate-800 dark:text-slate-100 truncate">${file.name}</p>
              <p class="text-[10px] text-slate-400">${file.type} • ${file.updated}</p>
            </div>
          </div>
          <span class="text-xs text-google-blue font-semibold shrink-0">Aç ↗</span>
        </a>
      `).join('');
    }

    function createDriveDoc(docType) {
      const map = {
        'Google Dokümanlar': { ext: 'docx', icon: '📄', url: 'https://docs.google.com/document/create' },
        'Google E-Tablolar': { ext: 'xlsx', icon: '📊', url: 'https://sheets.google.com/create' },
        'Google Slaytlar': { ext: 'pptx', icon: '📽️', url: 'https://slides.google.com/create' }
      };
      const meta = map[docType] || map['Google Dokümanlar'];
      driveFiles.unshift({ id: Date.now(), name: `Yeni_Belge_${driveFiles.length + 1}.${meta.ext}`, type: docType, icon: meta.icon, updated: 'Az önce', url: meta.url });
      localStorage.setItem('ghub_drive', JSON.stringify(driveFiles));
      renderDriveFiles();
      showToast(`${docType} oluşturuldu!`, 'success');
    }

    function renderKeepNotes() {
      const container = document.getElementById('keepNotesContainer');
      const countLabel = document.getElementById('keepCountLabel');
      if (!container) return;
      if (countLabel) countLabel.textContent = `${keepNotes.length} aktif not`;
      container.innerHTML = keepNotes.map(note => `
        <div class="p-2.5 rounded-2xl border ${note.color} flex items-start justify-between gap-2">
          <button onclick="toggleKeepNote(${note.id})" class="text-left text-xs leading-snug flex-1 ${note.done ? 'line-through opacity-60' : 'text-slate-800 dark:text-slate-100 font-medium'}">
            ${note.done ? '☑️' : '⬜'} ${note.text}
          </button>
          <button onclick="deleteKeepNote(${note.id})" class="text-[11px] text-slate-400 hover:text-red-500 px-1">✕</button>
        </div>
      `).join('');
    }

    function addKeepNote(e) {
      e.preventDefault();
      const input = document.getElementById('keepNoteInput');
      const text = input.value.trim();
      if (!text) return;
      const colors = ['bg-amber-50 dark:bg-amber-950/40 border-amber-200', 'bg-emerald-50 dark:bg-emerald-950/40 border-emerald-200', 'bg-blue-50 dark:bg-blue-950/40 border-blue-200'];
      keepNotes.unshift({ id: Date.now(), text, color: colors[keepNotes.length % colors.length], done: false });
      localStorage.setItem('ghub_keep', JSON.stringify(keepNotes));
      input.value = '';
      renderKeepNotes();
    }

    function toggleKeepNote(id) {
      keepNotes = keepNotes.map(n => n.id === id ? { ...n, done: !n.done } : n);
      localStorage.setItem('ghub_keep', JSON.stringify(keepNotes));
      renderKeepNotes();
    }

    function deleteKeepNote(id) {
      keepNotes = keepNotes.filter(n => n.id !== id);
      localStorage.setItem('ghub_keep', JSON.stringify(keepNotes));
      renderKeepNotes();
    }

    function focusKeepInput() {
      const input = document.getElementById('keepNoteInput');
      if (input) { input.scrollIntoView({ behavior: 'smooth', block: 'center' }); input.focus(); }
    }

    function askGemini(promptText) {
      const output = document.getElementById('geminiOutput');
      if (!output) return;
      const lower = promptText.toLowerCase();
      if (lower.includes('özet')) {
        output.innerHTML = `<strong>📋 Günün Özeti:</strong><br>• <strong>Gmail:</strong> ${emails.filter(e => e.unread).length} okunmamış ileti.<br>• <strong>Takvim:</strong> 10:30 ve 14:30 Meet toplantıları planlı.<br>• <strong>Keep:</strong> ${keepNotes.filter(n => !n.done).length} görev bekliyor.`;
      } else if (lower.includes('tasla') || lower.includes('e-posta')) {
        output.innerHTML = `<strong>✍️ E-posta Taslağı:</strong><br><em>"Merhaba Ekip, bugünkü Bursa operasyon toplantımızın özet notlarını Google Dokümanlar üzerinden paylaştım."</em>`;
      } else if (lower.includes('bursa')) {
        output.innerHTML = `<strong>🌲 Bursa Önerisi:</strong><br>D200 güzergahında trafik akıcı. İş çıkışı <strong>Osmangazi Koza Han</strong>'da kahve molası verebilir veya <strong>Mudanya Sahil</strong>'e geçebilirsiniz.`;
      } else {
        output.innerHTML = `<strong>"${promptText}"</strong> için Workspace verileriniz tarandı: Drive dosyalarınız güncel ve tüm servisler aktif.`;
      }
    }

    function handleGeminiForm(e) {
      e.preventDefault();
      const input = document.getElementById('geminiPromptInput');
      if (input.value.trim()) { askGemini(input.value.trim()); input.value = ''; }
    }

    function runInstantTranslate() {
      const text = (document.getElementById('translateInput')?.value || '').trim();
      const target = document.getElementById('targetLang')?.value || 'en';
      const output = document.getElementById('translateOutput');
      if (!output) return;
      const presets = {
        en: 'Hello, all Google tools are combined in a single dashboard!',
        tr: 'Merhaba, tüm Google araçları tek panelde birleşti!',
        de: 'Hallo, alle Google-Tools sind in einem einzigen Dashboard vereint!',
        es: '¡Hola, todas las herramientas de Google están combinadas en un solo panel!'
      };
      output.textContent = (text === 'Merhaba, tüm Google araçları tek panelde birleşti!' && presets[target]) ? presets[target] : `[${target.toUpperCase()}] ${text}`;
    }

    function swapLanguages() {
      const src = document.getElementById('sourceLang');
      const tgt = document.getElementById('targetLang');
      const temp = src.value;
      src.value = tgt.value === 'es' ? 'en' : tgt.value;
      tgt.value = temp;
      runInstantTranslate();
    }

    function copyTranslation() {
      const text = document.getElementById('translateOutput')?.textContent || '';
      const tempInput = document.createElement('textarea');
      tempInput.value = text;
      document.body.appendChild(tempInput);
      tempInput.select();
      document.execCommand('copy');
      document.body.removeChild(tempInput);
      showToast('Çeviri kopyalandı!', 'success');
    }

    function openGoogleTranslateTab() {
      const text = encodeURIComponent(document.getElementById('translateInput')?.value || '');
      const sl = document.getElementById('sourceLang')?.value || 'tr';
      const tl = document.getElementById('targetLang')?.value || 'en';
      window.open(`https://translate.google.com/?sl=${sl}&tl=${tl}&text=${text}&op=translate`, '_blank', 'noopener');
    }

    function toggleTrafficLayer() {
      trafficEnabled = !trafficEnabled;
      document.getElementById('trafficToggleBtn').textContent = trafficEnabled ? '🚦 Trafik: Açık' : '🚦 Trafik: Kapalı';
      document.getElementById('mainHighway').setAttribute('stroke', trafficEnabled ? '#34A853' : '#94A3B8');
    }

    function selectBursaPlace(name, meta, dist) {
      document.getElementById('selectedPlaceName').textContent = name;
      document.getElementById('selectedPlaceMeta').textContent = `${meta} (${dist})`;
      document.getElementById('openMapsLink').href = `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(name + ' Bursa')}`;
    }

    function openMeetModal(roomTitle) {
      document.getElementById('meetRoomTitle').textContent = roomTitle;
      document.getElementById('meetModal').classList.remove('hidden');
    }

    function toggleMeetControl(type) {
      meetState[type] = !meetState[type];
      document.getElementById('micToggleBtn').textContent = meetState.mic ? '🎙️ Mikrofon Açık' : '🔇 Mikrofon Kapalı';
      document.getElementById('camToggleBtn').textContent = meetState.cam ? '📷 Kamera Açık' : '🚫 Kamera Kapalı';
      document.getElementById('meetStatusBadge').textContent = `${meetState.mic ? 'Ses Açık' : 'Sessiz'} • ${meetState.cam ? 'HD Video' : 'Video Kapalı'}`;
    }

    function openVideoModal(title, channel, duration) {
      document.getElementById('videoModalTitle').textContent = title;
      document.getElementById('videoModalMeta').textContent = `${channel} • ${duration}`;
      document.getElementById('youtubeExternalLink').href = `https://www.youtube.com/results?search_query=${encodeURIComponent(title)}`;
      document.getElementById('videoModal').classList.remove('hidden');
    }

    function closeModal(modalId) { document.getElementById(modalId)?.classList.add('hidden'); }

    function switchCategory(cat) {
      const cards = document.querySelectorAll('.widget-card');
      const dirSection = document.getElementById('directorySection');
      cards.forEach(card => {
        if (cat === 'all') card.classList.remove('hidden');
        else if (cat === 'directory') card.classList.add('hidden');
        else card.classList.toggle('hidden', card.dataset.widgetCat !== cat);
      });
      if (dirSection) dirSection.classList.toggle('hidden', cat !== 'all' && cat !== 'directory');
      document.querySelectorAll('.nav-btn').forEach(btn => {
        const active = btn.dataset.cat === cat;
        btn.className = active
          ? 'nav-btn active w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium bg-blue-50 dark:bg-blue-950/50 text-google-blue transition'
          : 'nav-btn w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 transition';
      });
      document.querySelectorAll('.ios-tab-btn').forEach(btn => {
        const isTarget = btn.dataset.cat === cat;
        btn.classList.toggle('text-google-blue', isTarget);
        btn.classList.toggle('font-semibold', isTarget);
        btn.classList.toggle('text-slate-500', !isTarget);
      });
      closeMobileSidebar();
    }

    function executeWebSearch() {
      const q = document.getElementById('omniSearchInput').value.trim();
      window.open(q ? `https://www.google.com/search?q=${encodeURIComponent(q)}` : 'https://www.google.com', '_blank', 'noopener');
    }

    function setupEventListeners() {
      const searchInput = document.getElementById('omniSearchInput');
      const clearBtn = document.getElementById('clearSearchBtn');
      searchInput.addEventListener('input', (e) => {
        const val = e.target.value.trim().toLowerCase();
        clearBtn.classList.toggle('hidden', !val);
        renderDirectory(val);
      });
      searchInput.addEventListener('keydown', (e) => { if (e.key === 'Enter') executeWebSearch(); });
      clearBtn.addEventListener('click', () => { searchInput.value = ''; clearBtn.classList.add('hidden'); renderDirectory(''); });

      const launcherBtn = document.getElementById('appLauncherBtn');
      const launcherMenu = document.getElementById('appLauncherMenu');
      launcherBtn.addEventListener('click', (e) => { e.stopPropagation(); launcherMenu.classList.toggle('hidden'); });

      const qcBtn = document.getElementById('quickCreateBtn');
      const qcDrop = document.getElementById('quickCreateDropdown');
      qcBtn.addEventListener('click', (e) => { e.stopPropagation(); qcDrop.classList.toggle('hidden'); });

      document.addEventListener('click', () => { launcherMenu.classList.add('hidden'); qcDrop.classList.add('hidden'); });
      document.getElementById('mobileMenuBtn').addEventListener('click', () => {
        document.getElementById('sidebar').classList.remove('-translate-x-full');
        document.getElementById('sidebarBackdrop').classList.remove('hidden');
      });
      document.getElementById('sidebarBackdrop').addEventListener('click', closeMobileSidebar);
    }

    function closeMobileSidebar() {
      document.getElementById('sidebar').classList.add('-translate-x-full');
      document.getElementById('sidebarBackdrop').classList.add('hidden');
    }

    function closeQuickCreate() { document.getElementById('quickCreateDropdown').classList.add('hidden'); }

    function showToast(message, type = 'info') {
      const container = document.getElementById('toastContainer');
      const toast = document.createElement('div');
      const accent = type === 'success' ? 'border-l-4 border-l-google-green' : 'border-l-4 border-l-google-blue';
      toast.className = `pointer-events-auto bg-slate-900 text-white text-xs font-medium px-4 py-3 rounded-xl shadow-xl ${accent} flex items-center gap-2 animate-card`;
      toast.innerHTML = `<span>${type === 'success' ? '✓' : 'ℹ️'}</span><span>${message}</span>`;
      container.appendChild(toast);
      setTimeout(() => { toast.remove(); }, 2600);
    }
  </script>
</body>
</html>
"""#
}
