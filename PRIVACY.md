# Privacy

Spy (iOS) is a `WKWebView` shell around the web app at
`https://spy.mehrad.qzz.io`. The native shell has no analytics, no ads, and
no third-party SDKs. This document describes the data flows between the
shell, the device, and the web app so there are no surprises.

## What the shell sends to the web app

- **APNs device token**: when iOS issues a push token, the shell forwards
  it to the web app as a `push-token` JavaScript event, so the server can
  send push notifications to this device.
- **Push notification payloads**: when a push notification arrives (or is
  tapped), its full payload (`userInfo`) is passed to the web app as a
  `push-notification` / `push-notification-click` JavaScript event.
- **Notification permission state**: when the web app asks, the shell
  reports whether notifications are granted/denied/etc.
- **User-Agent**: requests carry a Safari-like User-Agent that includes
  the device model (e.g. iPhone/iPad) and the iOS version, plus a
  `PWAShell` marker.
- **`app-platform` cookie**: a first-party cookie (`app-platform = iOS App
  Store`, Secure, ~1 year expiry) is set for `spy.mehrad.qzz.io` so the web
  app knows it is running inside the iOS shell.

## Permissions the web app may request

The shell declares usage descriptions for, and the web app may trigger iOS
permission prompts for:

- **Camera** (`NSCameraUsageDescription`)
- **Microphone** (`NSMicrophoneUsageDescription`)
- **Location while in use** (`NSLocationWhenInUseUsageDescription`)
- **Notifications** (alerts, badges, sounds)

iOS asks the user before granting each of these; denying a permission
simply means the corresponding web feature won't work. The shell itself
does not access the camera, microphone, or location — only web content
running in the web view can, after the user grants permission.

## Network and storage

- The shell only loads `https://spy.mehrad.qzz.io` in the web view
  (app-bound domains, exact host match). External links open in Safari or
  another app. App Transport Security defaults apply (no arbitrary-loads
  exception), so connections are HTTPS.
- Cookies and web storage are kept in the web view's default website data
  store, like in a browser, and persist between launches.
- Whatever data the web app itself collects is governed by that service,
  not by this shell.

## Contact

Questions: open an issue in this repository.
