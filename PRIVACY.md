# Privacy

Spy Game (iOS) is a `WKWebView` shell around «بازی جاسوس» (Spy Game), the
party word game at `https://spy.mehrad.qzz.io`. The game has no accounts
or login. The native shell has no analytics, no ads, and no third-party
SDKs. This document describes the data flows between the shell, the
device, and the web app so there are no surprises.

## What the shell sends to the web app

- **User-Agent**: requests carry a Safari-like User-Agent that includes
  the device model (e.g. iPhone/iPad) and the iOS version, plus a
  `PWAShell` marker.
- **`app-platform` cookie**: a first-party cookie (`app-platform = iOS App
  Store`, Secure, ~1 year expiry) is set for `spy.mehrad.qzz.io` so the web
  app knows it is running inside the iOS shell.

That is all. In particular:

- **No push notifications**: the shell does not register for remote
  notifications, holds no APNs entitlement, and forwards no device token
  or notification payload anywhere. The game does not use push.
- **No camera, microphone, or location**: the shell declares no usage
  descriptions or entitlements for them, so neither the shell nor web
  content in the web view can trigger those permission prompts.

## Network and storage

- The shell only loads `https://spy.mehrad.qzz.io` in the web view
  (app-bound domains, exact host match). External links open in Safari or
  another app. App Transport Security defaults apply (no arbitrary-loads
  exception), so connections are HTTPS.
- Cookies and web storage are kept in the web view's default website data
  store, like in a browser, and persist between launches. The web app's
  service worker caches the game (page, word list, fonts, icons) so it can
  be played offline.
- Whatever data the web app itself collects is governed by that service,
  not by this shell.

## Contact

Questions: open an issue in this repository.
