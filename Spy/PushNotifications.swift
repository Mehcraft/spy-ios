import WebKit
import UserNotifications

// MARK: - Permission helpers

func returnPermissionResult(isGranted: Bool) {
    DispatchQueue.main.async {
        let detail = isGranted ? "'granted'" : "'denied'"
        Spy.webView.evaluateJavaScript(
            "this.dispatchEvent(new CustomEvent('push-permission-request', { detail: \(detail) }))"
        )
    }
}

func returnPermissionState(state: String) {
    DispatchQueue.main.async {
        Spy.webView.evaluateJavaScript(
            "this.dispatchEvent(new CustomEvent('push-permission-state', { detail: '\(state)' }))"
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
func checkViewAndEvaluate(event: String, detail: String) {
    if !Spy.webView.isHidden && !Spy.webView.isLoading {
        DispatchQueue.main.async {
            Spy.webView.evaluateJavaScript(
                "this.dispatchEvent(new CustomEvent('\(event)', { detail: \(detail) }))"
            )
        }
    } else {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            checkViewAndEvaluate(event: event, detail: detail)
        }
    }
}

func sendPushToWebView(userInfo: [AnyHashable: Any]) {
    guard let data = try? JSONSerialization.data(withJSONObject: userInfo),
          let json = String(data: data, encoding: .utf8) else {
        print("ERROR: userInfo parsing problem")
        return
    }
    checkViewAndEvaluate(event: "push-notification", detail: json)
}

func sendPushClickToWebView(userInfo: [AnyHashable: Any]) {
    guard let data = try? JSONSerialization.data(withJSONObject: userInfo),
          let json = String(data: data, encoding: .utf8) else {
        print("ERROR: userInfo parsing problem")
        return
    }
    checkViewAndEvaluate(event: "push-notification-click", detail: json)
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
