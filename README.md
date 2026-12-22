# Spy Game (iOS)

A minimal iOS shell app that loads **«بازی جاسوس» (Spy Game)**, the
Spyfall-style party word game at [spy.mehrad.qzz.io](https://spy.mehrad.qzz.io),
in a `WKWebView` — essentially a PWA wrapper so the game can be installed
and used like a native app on iPhone/iPad. The game needs no account or
login; players just open it and play on one device.

Despite the name, this is **not** spyware and contains no tracking or
surveillance code. It is a thin native wrapper around the game website:
all game logic lives in the web app itself (which also caches itself for
offline play via its own service worker). The native layer only provides
things a plain website can't do well on iOS:

- **App-bound domain restriction**: navigation is limited to
  `spy.mehrad.qzz.io` (exact host match, `WKAppBoundDomains`); external
  links open in Safari / the relevant app.
- Universal links and custom-scheme URLs that point at the game domain are
  routed into the web view.
- Pull-to-refresh, print support, file downloads, and native
  alert/confirm/prompt panels.
- An `app-platform` cookie and a Safari-like User-Agent so the web app can
  detect it is running inside the iOS shell.

The app does **not** use push notifications, camera, microphone, or
location, and declares no usage descriptions or entitlements for them.

See [PRIVACY.md](PRIVACY.md) for exactly what data flows between the shell
and the web app.

## Building

Requires Xcode and CocoaPods (the `Podfile` declares no pods; it exists so
the workspace is generated consistently).

```sh
pod install
open Spy.xcworkspace
```

Then build/run the `Spy` scheme as usual (the home-screen display name is
"Spy Game"). The app loads `https://spy.mehrad.qzz.io` on launch (see
`Spy/Settings.swift`).

### Unsigned IPA via GitHub Actions

`.github/workflows/ios.yml` builds an **unsigned** IPA on a macOS runner:
push a `v*` tag (or run the workflow manually) and download the
`Spy-Unsigned-IPA` artifact. An unsigned IPA cannot be installed directly —
it must be signed with your own certificate/provisioning profile (e.g. via
AltStore, Sideloadly, or Xcode) before installing on a device.

A Codemagic config (`codemagic.yaml`) is also included for signed builds.

## Configuration

`Spy/Settings.swift` holds the root URL, the allowed/auth origins
(must stay in sync with `WKAppBoundDomains` in `Spy/Info.plist`), the
platform cookie, and UI options.

## License

[MIT](LICENSE) © Mehrad Farhadi (Mehcraft)
