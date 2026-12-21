import WebKit

struct Cookie {
    var name: String
    var value: String
}

// URL for first launch
let rootUrl = URL(string: "https://spy.mehrad.qzz.io")!

// Allowed origins — must also appear in Info.plist under WKAppBoundDomains
let allowedOrigins: [String] = ["spy.mehrad.qzz.io"]

// Auth origins open in a modal with a back toolbar.
// Must also appear in Info.plist under WKAppBoundDomains (allowedOrigins + authOrigins <= 10)
let authOrigins: [String] = []

let platformCookie = Cookie(name: "app-platform", value: "iOS App Store")

// UI options
let displayMode    = "standalone"  // "standalone" or "fullscreen"
let adaptiveUIStyle = true          // iOS 15+: auto dark/light from WebView background
let overrideStatusBar = false        // iOS 13-14 only
let statusBarTheme = "dark"         // "dark" or "light" (used with overrideStatusBar)
let pullToRefresh  = true           // pull-down to refresh

/// Exact-host allowlist check. Substring matching would also accept
/// look-alike hosts such as "spy.mehrad.qzz.io.evil.example".
func isAllowedHost(_ host: String?) -> Bool {
    guard let host = host?.lowercased() else { return false }
    return (allowedOrigins + authOrigins).contains { $0.lowercased() == host }
}

/// Only https URLs on an exactly-allowlisted host may be loaded/navigated to.
func isAllowedURL(_ url: URL) -> Bool {
    return url.scheme?.lowercased() == "https" && isAllowedHost(url.host)
}
