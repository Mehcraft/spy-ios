import WebKit
import UserNotifications

// MARK: - Safe JavaScript value encoding

/// Returns `value` as a JSON string literal (including the surrounding
/// double quotes), safe to embed in evaluateJavaScript source.
/// Never interpolate raw strings into JavaScript: a quote or backslash
/// in the value would break out of the string literal (JS injection).
func jsStringLiteral(_ value: String) -> String {
    guard let data = try? JSONSerialization.data(withJSONObject: [value]),
          let json = String(data: data, encoding: .utf8),
          json.count >= 2 else {
        return "\"\""
    }
    // Strip the surrounding [ ] added by encoding a one-element array.
    return String(json.dropFirst().dropLast())
}

/// Serializes a push payload to JSON for embedding as a JS object literal.
/// Returns nil if the payload contains non-JSON values.
func jsJSONLiteral(_ object: [AnyHashable: Any]) -> String? {
    guard JSONSerialization.isValidJSONObject(object),
          let data = try? JSONSerialization.data(withJSONObject: object),
          let json = String(data: data, encoding: .utf8) else {
        return nil
    }
    // U+2028/U+2029 are valid in JSON strings but were line terminators
    // in older JavaScript string literals; escape them defensively.
    return json
        .replacingOccurrences(of: "\u{2028}", with: "\\u2028")
        .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
}

// MARK: - Permission helpers

func returnPermissionResult(isGranted: Bool) {
    DispatchQueue.main.async {
        let detail = jsStringLiteral(isGranted ? "granted" : "denied")
        Spy.webView.evaluateJavaScript(
            "this.dispatchEvent(new CustomEvent('push-permission-request', { detail: \(detail) }))"
        )
    }
}

func returnPermissionState(state: String) {
    DispatchQueue.main.async {
        Spy.webView.evaluateJavaScript(
            "this.dispatchEvent(new CustomEvent('push-permission-state', { detail: \(jsStringLiteral(state)) }))"
        )
    }
}

func handlePushPermission() {
    UNUserNotificationCenter.current().getNotificationSettings { settings in
        switch settings.authorizationStatus {
        case .notDetermined:
            UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            ) { granted, error in
                guard error == nil else {
                    returnPermissionResult(isGranted: false)
                    return
                }
                returnPermissionResult(isGranted: granted)
                if granted {
                    DispatchQueue.main.async {
                        UIApplication.shared.registerForRemoteNotifications()
                    }
                }
            }
        case .denied:
            returnPermissionResult(isGranted: false)
        case .authorized, .ephemeral, .provisional:
            returnPermissionResult(isGranted: true)
        @unknown default:
            break
        }
    }
}

func handlePushState() {
    UNUserNotificationCenter.current().getNotificationSettings { settings in
        switch settings.authorizationStatus {
        case .notDetermined:  returnPermissionState(state: "notDetermined")
        case .denied:         returnPermissionState(state: "denied")
        case .authorized:     returnPermissionState(state: "authorized")
        case .ephemeral:      returnPermissionState(state: "ephemeral")
        case .provisional:    returnPermissionState(state: "provisional")
        @unknown default:     returnPermissionState(state: "unknown")
        }
    }
}

// MARK: - Token

func handleAPNsToken() {
    // The token is already forwarded in AppDelegate.didRegisterForRemoteNotificationsWithDeviceToken.
    // This function is kept so existing JS message handlers still compile.
}

// MARK: - Sending events to the web view

/// Waits until the web view is visible and idle, then fires a CustomEvent.
/// `detailJSON` must already be a JSON literal (see jsStringLiteral /
/// jsJSONLiteral) — never pass a raw, unescaped string here.
func checkViewAndEvaluate(event: String, detailJSON: String) {
    if !Spy.webView.isHidden && !Spy.webView.isLoading {
        DispatchQueue.main.async {
            Spy.webView.evaluateJavaScript(
                "this.dispatchEvent(new CustomEvent(\(jsStringLiteral(event)), { detail: \(detailJSON) }))"
            )
        }
    } else {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            checkViewAndEvaluate(event: event, detailJSON: detailJSON)
        }
    }
}

func sendPushToWebView(userInfo: [AnyHashable: Any]) {
    guard let json = jsJSONLiteral(userInfo) else {
        print("ERROR: userInfo parsing problem")
        return
    }
    checkViewAndEvaluate(event: "push-notification", detailJSON: json)
}

func sendPushClickToWebView(userInfo: [AnyHashable: Any]) {
    guard let json = jsJSONLiteral(userInfo) else {
        print("ERROR: userInfo parsing problem")
        return
    }
    checkViewAndEvaluate(event: "push-notification-click", detailJSON: json)
}

// MARK: - Subscribe message (kept for JS API compatibility, no-ops without FCM)

class SubscribeMessage {
    var topic = ""
    var eventValue = ""
    var unsubscribe = false

    struct Keys {
        static let TOPIC = "topic"
        static let UNSUBSCRIBE = "unsubscribe"
        static let EVENTVALUE = "eventValue"
    }

    convenience init(dict: [String: Any]) {
        self.init()
        topic        = dict[Keys.TOPIC]       as? String ?? ""
        unsubscribe  = dict[Keys.UNSUBSCRIBE] as? Bool   ?? false
        eventValue   = dict[Keys.EVENTVALUE]  as? String ?? ""
    }
}

func handleSubscribeTouch(message: WKScriptMessage) {
    // Firebase topic subscriptions are removed.
    // If you re-add FCM, restore Messaging.messaging().subscribe/unsubscribe here.
    print("push-subscribe received (no-op — FCM not configured)")
}
