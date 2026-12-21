# Bidinfluence SDK for iOS (AppLovin MAX)

Single CocoaPod that bundles the Bidinfluence runtime and the AppLovin MAX custom SDK adapter.

Repository: [https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS](https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS)

## Requirements

| Pod | Minimum iOS | Video implementation | For |
| --- | ---: | --- | --- |
| `BidinfluenceSDKAppLovin` | iOS 15+ | Modern Google IMA | **Recommended** default |
| `BidinfluenceSDKAppLovinLegacy` | iOS 14+ | Legacy AVPlayer VAST | Apps that must support iOS 14 |

> **Warning:** Install only one Bidinfluence AppLovin pod. Do not install the modern and legacy variants in the same target.

- Xcode 15+
- Swift 5.9+
- CocoaPods (recommended integration path)
- AppLovin MAX SDK 13.x (included transitively)

## Installation

Podspecs are hosted **in this GitHub repository** (CocoaPods spec-repo layout). **CocoaPods Trunk is not used.**

### Modern (recommended, iOS 15+)

```ruby
platform :ios, '15.0'
use_frameworks!

source 'https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS.git'
source 'https://cdn.cocoapods.org/'

target 'YourApp' do
  pod 'BidinfluenceSDKAppLovin', '1.0.0'
end
```

See [`Podfile.example`](Podfile.example).

`BidinfluenceSDKAppLovin` pulls `AppLovinSDK` (`~> 13.2`, i.e. `>= 13.2.0` and `< 14.0`) and `GoogleAds-IMA-iOS-SDK` (`~> 3.32.0`, i.e. `>= 3.32.0` and `< 3.33.0`) transitively.

> **AppLovin pin:** You do **not** need `pod 'AppLovinSDK', ...` in your Podfile — Bidinfluence pulls it automatically. If you already pin AppLovin, use **13.2.0+**. On **iOS 14** use **13.2.x**; on **iOS 15+** you may use **13.6.x**.

### Legacy (iOS 14+)

```ruby
platform :ios, '14.0'
use_frameworks!

source 'https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS.git'
source 'https://cdn.cocoapods.org/'

target 'YourApp' do
  pod 'BidinfluenceSDKAppLovinLegacy', '1.0.0'
end
```

See [`Podfile.legacy.example`](Podfile.legacy.example).

`BidinfluenceSDKAppLovinLegacy` uses the same module (`BidinfluenceSDK`) and MAX adapter (`ALBidinfluenceMediationAdapter`) with an AVPlayer-based VAST player. It does **not** depend on Google IMA.

```bash
pod install --repo-update
```

Open the generated `.xcworkspace` in Xcode.

### Swift Package Manager

SPM support is experimental and **modern iOS 15+ only**. For legacy iOS 14+, use CocoaPods (`BidinfluenceSDKAppLovinLegacy`). AppLovin does not officially distribute MAX mediation adapters via SPM, so **CocoaPods is the recommended integration method**.

CocoaPods uses pessimistic version constraints (`~>`), while `Package.swift` pins **exact** dependency versions:

| Dependency | CocoaPods (`BidinfluenceSDKAppLovin`) | Swift Package Manager |
| --- | --- | --- |
| Google IMA | `~> 3.32.0` (`>= 3.32.0`, `< 3.33.0`) | `3.32.0` (exact) |
| AppLovin MAX | `~> 13.2` (`>= 13.2.0`, `< 14.0`) | `13.2.0+` (`from:`) |

---

## Choose your integration path

| Path | When to use | `BidinfluenceSDK.initialize` required? |
|---|---|---|
| **[A — AppLovin MAX](#integration-a--applovin-max)** | Mediation waterfall, standard MAX ad units | **No** (adapter initializes SDK) |
| **[B — Direct SDK](#integration-b--direct-bidinfluence-sdk)** | Direct API calls, native ads, custom UI | **Yes** |
| **Both** | MAX for some formats, direct SDK for others | Optional early init for direct path |

Adapter-specific notes: [`applovin-adapter/README.md`](applovin-adapter/README.md)

---

## Integration A — AppLovin MAX

### 1. MAX Dashboard

Follow [Integrating custom SDK networks](https://support.axon.ai/en/max/mediated-network-guides/integrating-custom-sdk-networks/):

1. **MAX → Mediation → Manage → Networks → Add Custom Network**
   - Network Type: **SDK**
   - Name: **Bidinfluence**
   - **iOS Adapter Class Name:** `ALBidinfluenceMediationAdapter`
2. **MAX → Ad Units** — enable **Bidinfluence** on each ad unit and set **Placement ID** per format (banner, interstitial, rewarded).

| Field | Value |
|---|---|
| **iOS Adapter Class Name** | `ALBidinfluenceMediationAdapter` |
| **`app_id` (Server Parameters)** | Bidinfluence **application / init** identifier (optional on iOS; matches Android init) |
| **Placement ID** | Bidinfluence **placement** id for that ad unit |

> Ad requests use MAX **Placement ID** (`21978`, `21488`, …), not `app_id`. Same as [Android MAX setup](https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-Android#max-parameters).

**Optional server parameters:** `request_authority`, `ssp_host`, `enable_logging` / `enableLogging`, `enable_debug_mode` / `enableDebugMode` / `debug`, `user_id` / `userId`, `auto_close` / `autoClose` (default `false`).

**Publisher logs:** filter console output by tag **`BidinfluenceMAX`** to capture ad request URLs, HTTP status, placement ids, and load results. See [Publisher logging guide](applovin-adapter/README.md#publisher-logging-bidinfluencemax) for `enable_logging` setup and expected log lines.

### 2. Initialize MAX

```swift
import AppLovinSDK

let initConfig = ALSdkInitializationConfiguration(sdkKey: "YOUR_SDK_KEY") { builder in
    builder.mediationProvider = ALMediationProviderMAX
}
ALSdk.shared().initialize(with: initConfig) { _ in
    // MAX ready
}
```

You do **not** need `BidinfluenceSDK.initialize(...)` for standard MAX mediation. The adapter initializes the Bidinfluence runtime when MAX loads the custom network.

### 3. Load ads with MAX APIs

```swift
import AppLovinSDK

// Banner
let bannerView = MAAdView(adUnitIdentifier: "YOUR_BANNER_AD_UNIT_ID")
bannerView.delegate = self
view.addSubview(bannerView)
bannerView.loadAd()

// MREC
let mrecView = MAAdView(adUnitIdentifier: "YOUR_MREC_AD_UNIT_ID", adFormat: .mrec)
mrecView.delegate = self
mrecView.loadAd()

// Interstitial
let interstitial = MAInterstitialAd(adUnitIdentifier: "YOUR_INTERSTITIAL_AD_UNIT_ID")
interstitial.delegate = self
interstitial.load()
// interstitial.show() when delegate reports ready

// Rewarded
let rewarded = MARewardedAd.shared(withAdUnitIdentifier: "YOUR_REWARDED_AD_UNIT_ID")
rewarded.delegate = self
rewarded.load()
// rewarded.show() when delegate reports ready
```

### 4. Verify

- Use **Mediation Debugger** (`ALSdk.shared().showMediationDebugger()`).
- Confirm Bidinfluence appears in the waterfall.
- When Bidinfluence wins: `network=Bidinfluence` in MAX logs.

### Supported MAX formats

- Banner, MREC, Leader
- Interstitial (video)
- Rewarded (video)

**Not supported:** Native MAX. Use [direct SDK](#integration-b--direct-bidinfluence-sdk) for native ads.

---

## Integration B — Direct Bidinfluence SDK

Use this when calling Bidinfluence APIs directly without MAX mediation.

### 1. Initialize SDK

Call **once** at app startup, before the first ad request:

```swift
import BidinfluenceSDK

let config = SDKConfig.Builder()
    .adRequestAuthority("ssp.example.com")   // optional SSP host override
    .userId("publisher-user-123")            // optional, for postbacks
    .autoClose(false)                        // default: keep fullscreen open after video
    .enableLogging(true)                     // optional, for debugging
    .build()

BidinfluenceSDK.initialize(config: config)
```

Update user id after login without re-initializing:

```swift
BidinfluenceSDK.setUserId("new-user-id")
```

### 2. Implement `AdCallback`

```swift
import BidinfluenceSDK

final class MyAdDelegate: NSObject, AdCallback {
    func onAdLoading(_ placementId: String) { }
    func onAdLoaded(_ placementId: String) { }
    func onAdDisplayed(_ placementId: String) { }
    func onAdClicked(_ placementId: String) { }
    func onAdClosed(_ placementId: String) { }
    func onAdFailed(_ placementId: String, errorCode: Int, errorMessage: String) {
        // e.g. 204 = no fill (not a crash)
    }

    // Optional for video:
    func onVideoAdStarted(_ placementId: String) { }
    func onVideoAdCompleted(_ placementId: String) { }
}
```

### 3. Set presenter for fullscreen ads

Before showing fullscreen video or native ads, bind the hosting view controller:

```swift
override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    BidinfluenceSDK.setDisplayViewController(self)
}
```

Or pass the presenter explicitly in `showVideoAd(from:placementId:callback:)` / `showNativeAd(from:...)`.

### 4. Load and show ads

#### Banner (inline)

```swift
let delegate = MyAdDelegate()
let banner = BidinfluenceSDK.getBannerAdView("YOUR_PLACEMENT_ID", position: .footer, callback: delegate)
banner.setBannerDimensions(width: 320, height: 50)

// Add to your layout with explicit width/height constraints (320×50)
containerView.addSubview(banner)
```

Convenience methods (banner attaches to screen automatically):

```swift
BidinfluenceSDK.showFooterBanner("YOUR_PLACEMENT_ID", in: self, callback: delegate)
```

#### Video (inline preview)

```swift
let videoView = BidinfluenceSDK.getVideoAdView("YOUR_PLACEMENT_ID", delegate)
if let video = videoView as? VideoAdView {
    video.setParentViewController(self)
}
// Pin video view to container edges in your layout
containerView.addSubview(videoView)
```

#### Video (fullscreen)

```swift
BidinfluenceSDK.showVideoAd(from: self, placementId: "YOUR_PLACEMENT_ID", callback: delegate)
```

#### Rewarded (fullscreen)

```swift
BidinfluenceSDK.showRewardedAd(from: self, placementId: "YOUR_PLACEMENT_ID", callback: delegate)
```

#### Native (inline)

```swift
let nativeView = BidinfluenceSDK.getNativeAdView("YOUR_PLACEMENT_ID", width: 320, height: 250, delegate)
// Add with 320×250 constraints
containerView.addSubview(nativeView)
```

#### Native (fullscreen)

```swift
BidinfluenceSDK.showNativeAd(
    from: self,
    placementId: "YOUR_PLACEMENT_ID",
    width: 320,
    height: 480,
    callback: delegate
)
```

### Direct SDK format summary

| Format | Inline API | Fullscreen API |
|---|---|---|
| Banner | `getBannerAdView` / `showFooterBanner` | — |
| Video | `getVideoAdView` | `showVideoAd` |
| Rewarded | — | `showRewardedAd` |
| Native | `getNativeAdView` | `showNativeAd` |
| Image | `getImageAdView` | `showImageAd` |

### MAX + Direct SDK in the same app

- You may call `BidinfluenceSDK.initialize(...)` early for direct ads; the MAX adapter will not re-initialize if the SDK is already initialized.
- If you only use MAX, skip manual `BidinfluenceSDK.initialize`.
- SSP override for MAX can be passed via dashboard server parameters (`request_authority` / `ssp_host`) instead of `SDKConfig`.

---

## Video behavior

Video playback depends on which pod you install:

| Pod | Video engine | Used for |
| --- | --- | --- |
| `BidinfluenceSDKAppLovin` | Google IMA (`GoogleAds-IMA-iOS-SDK`) | MAX interstitial/rewarded, direct `getVideoAdView` / `showVideoAd` |
| `BidinfluenceSDKAppLovinLegacy` | AVPlayer VAST (`LegacyVideoAdHandler`) | Same public APIs; **no Google IMA** |

During MAX load, the adapter fetches and caches the Bidinfluence response. Show presents from the cached payload without a second network request.

Fullscreen video layout fills the screen edge-to-edge. Video may letterbox to preserve aspect ratio.

### Modern only (`BidinfluenceSDKAppLovin`)

```swift
BidinfluenceSDK.configureVideoPlayer(type: .ima) // default
// or .custom with BidinfluenceCustomVideoPlayerFactory — see bidinfluenceSdk docs
```

Call before MAX initialization if you use a custom IMA-based player.

### Legacy only (`BidinfluenceSDKAppLovinLegacy`)

- MP4 progressive media and supported VAST inline/wrapper flows (no VPAID, no Google IMA).
- `BidinfluenceSDK.getIMAVideoAdView` is **not** available; use `getVideoAdView` or `showVideoAd`.
- `BidinfluenceSDK.configureVideoPlayer` IMA options do not apply.

---

## Error codes

Ad failures are reported through `AdCallback.onAdFailed(placementId, errorCode, errorMessage)` using stable codes in `AdErrorCode` (for example **204** for HTTP no-fill). See [docs/errors.md](docs/errors.md).

---

## Troubleshooting

| Issue | Fix |
|---|---|
| `CocoaPods could not find compatible versions for pod "AppLovinSDK"` | Remove your explicit `AppLovinSDK` pin and let Bidinfluence resolve it. On **iOS 14** use AppLovin **13.2.x**; **13.6.x** may require iOS 15+ |
| `Unable to find a specification for 'BidinfluenceSDKAppLovin'` | Add `source 'https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS.git'` to Podfile, run `pod install --repo-update` |
| `Unable to find a specification for 'BidinfluenceSDKAppLovinLegacy'` | Use **`1.0.0`**, add the Git `source` above, run `pod install --repo-update` |
| Installing both pods in one target | Use **only one** pod per target — `BidinfluenceSDKAppLovin` (iOS 15+) **or** `BidinfluenceSDKAppLovinLegacy` (iOS 14+) |
| MAX ads do not load | Confirm **App ID** = correct Bidinfluence **Placement ID**; check Mediation Debugger |
| Direct ads not visible | Ensure ad views have explicit width/height Auto Layout constraints |
| `Empty ad unit ID` crash (MAX) | Do not create `MAInterstitialAd` / `MARewardedAd` with empty ad unit IDs |
| HTTP 204 / no fill | Code `204` is expected when SSP has no ad; not a crash |
| Custom network not found | Class name must be exactly `ALBidinfluenceMediationAdapter` |

---

## Sample app (testing)

Use the sibling test app **`BidinfluenceSDKAppLovinTestApp`** (next to this repository):

```text
workspace/
  AppLovin-SDK-for-Bidinfluence-iOS/     # SDK + adapter (this repo)
  BidinfluenceSDKAppLovinTestApp/         # UIKit test harness
```

| Tab | Tests |
|---|---|
| Banner / Video / Native | Direct SDK API |
| MAX | `MAAdView` / `MAInterstitialAd` / `MARewardedAd` via adapter |

The in-repo `testApp*` and `legacyIntegration/` folders are **gitignored** (local QA only). Use the sibling test app for publisher QA.

---

## Publisher quick checklist

### AppLovin MAX

1. Add pod `BidinfluenceSDKAppLovin` **`1.0.0`** (iOS 15+) or `BidinfluenceSDKAppLovinLegacy` **`1.0.0`** (iOS 14+) → `pod install --repo-update`
2. Dashboard: custom network `ALBidinfluenceMediationAdapter`, enable on ad units, **App ID** = placement ID
3. Initialize MAX with your SDK key
4. Load ads with `MAAdView` / `MAInterstitialAd` / `MARewardedAd`
5. Verify with Mediation Debugger

### Direct SDK

1. Add pod `BidinfluenceSDKAppLovin` **`1.0.0`** (iOS 15+) or `BidinfluenceSDKAppLovinLegacy` **`1.0.0`** (iOS 14+) → `pod install --repo-update`
2. Call `BidinfluenceSDK.initialize(config:)` at startup
3. Implement `AdCallback`
4. Call `setDisplayViewController` before fullscreen show
5. Use `getBannerAdView` / `getVideoAdView` / `showVideoAd` / `getNativeAdView` / `showNativeAd`

See also [`applovin-adapter/README.md`](applovin-adapter/README.md), [`docs/errors.md`](docs/errors.md), and [`RELEASE.md`](RELEASE.md).

## License

MIT. See [LICENSE](LICENSE).

## Version

Current release: **1.0.0** for both pods.

| Pod | Version | Minimum iOS |
| --- | ---: | ---: |
| `BidinfluenceSDKAppLovin` | **1.0.0** | 15.0 |
| `BidinfluenceSDKAppLovinLegacy` | **1.0.0** | 14.0 |
