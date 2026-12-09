# NewOS

An interactive iOS 27 simulator for older iPhones. It uses only iOS 15 APIs, so it
runs on iOS 15.0 and later.

## Download

- Docs and IPA: <https://newos-dou74f.freebuff.site>
- Release with the IPA: <https://github.com/RunContainer-7/NewOS/releases/tag/v27.0-unsigned>
- Build runs: <https://github.com/RunContainer-7/NewOS/actions/workflows/build-ipa.yml>

The IPA is unsigned. Sign it with AltStore, Sidekick, Sideloadly or your own
certificate before you install it. HealthKit needs a signing profile with the
HealthKit entitlement; without it, the Health app shows a clear message.

## Build

GitHub Actions builds the app on a `macos-15` runner:

1. `xcodegen generate` creates `NewOS.xcodeproj` from `project.yml`.
2. `xcodebuild -sdk iphoneos ... CODE_SIGNING_ALLOWED=NO` builds for a generic device.
3. The workflow installs the app in an iOS Simulator, launches it, checks that the
   process is alive and saves a screenshot artifact.
4. `Payload/NewOS.app` is zipped into `NewOS-unsigned.ipa`.
5. The IPA is uploaded as an artifact and attached to the `v27.0-unsigned` release.

There is no signing step, because the repository has no Apple Developer certificate.

## Layout

```
Package.swift                  SwiftPM package, iOS 15 deployment target
xtool.yml, Support/Info.plist  xtool build (unsigned device build)
project.yml                    XcodeGen project for GitHub Actions
Support/Info-Xcode.plist       Info.plist used by the Xcode build
Support/NewOS.entitlements     HealthKit entitlement for a signed install
Sources/NewOS/
  NewOSApp.swift               Entry point, hidden status bar
  Core/                        OS state, assistant, system information
  Design/                      Liquid Glass, controls, wallpapers, theme
  Views/                       Lock screen, Home Screen, Control Center, Siri, root
  BuiltInApps/                 Settings, Browser, Notes, Calculator, Terminal, Photos,
                               Camera, Contacts, Calendar, Music, Shortcuts, Clock,
                               Reminders, Voice Memos, Files, Maps, Weather, Health,
                               Compass, Stocks
```

## What is inside

- Backported Liquid Glass: `UIVisualEffectView` blur, specular sheen, angled edge,
  spring press physics, 0.5x to 1.5x intensity.
- Lock screen with a large glass clock, glass widgets, frosted notifications and
  a flashlight button that turns on the real LED.
- Home Screen with a clear dock, search pill, live Dynamic Island and layered icons.
- Control Center with glass modules, a real system volume slider, a real screen
  brightness slider and links to Settings for the radios.
- An offline assistant with an iridescent border and command handling. It reports
  the real battery level and opens every built-in app.
- Real data: Photos (PhotoKit), Camera (AVCapture, saves to Photos), Contacts,
  Calendar and Reminders (EventKit), Voice Memos (AVAudioRecorder), Maps (MapKit),
  Weather (Open-Meteo), Health (HealthKit), Stocks (Stooq) and Music (MediaPlayer).
  iOS shows its own permission alert.
- Photos has Library, For You, Albums and Search tabs, with Years/Months/Days/All
  Photos, video playback, a Places map and a working favorite/share/info viewer.
  The shell is `PhotosAppView.swift`; the tabs are in `PhotosTabs.swift`.
- Home Screen has two live widgets: local weather and today's calendar.
- Built-in apps: Settings, WKWebView browser, Notes (UserDefaults), Calculator,
  Terminal with `neofetch`, Photos, Camera, Contacts, Calendar, Music, Shortcuts,
  Clock, Reminders, Voice Memos, Files, Maps, Weather, Health, Compass and Stocks.
