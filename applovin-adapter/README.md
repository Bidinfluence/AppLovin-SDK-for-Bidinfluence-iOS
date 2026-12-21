# Bidinfluence + AppLovin MAX (iOS)

**Release 1.0.0** · CocoaPods `BidinfluenceSDKAppLovin` (iOS 15+) or `BidinfluenceSDKAppLovinLegacy` (iOS 14+)

AppLovin MAX custom network adapter for the Bidinfluence iOS SDK. The adapter ships inside the same pod as the runtime — no separate SDK pod is required for mediation.

**Related docs:** [Main README](../README.md) · [Error codes](../docs/errors.md) · [CHANGELOG](../CHANGELOG.md) · [RELEASE](../RELEASE.md)

## Pod variants

| Pod | Version | Minimum iOS | Video engine | Transitive deps |
| --- | ---: | ---: | --- | --- |
| `BidinfluenceSDKAppLovin` | **1.0.0** | 15.0 | Google IMA VAST | `AppLovinSDK`, `GoogleAds-IMA-iOS-SDK` |
| `BidinfluenceSDKAppLovinLegacy` | **1.0.0** | 14.0 | AVPlayer VAST | `AppLovinSDK` only |

> Install only one Bidinfluence AppLovin pod per target. Do not install the modern and legacy variants in the same target.

Both pods expose:

- Swift module: **`BidinfluenceSDK`**
- MAX adapter: **`ALBidinfluenceMediationAdapter`**

Publisher Swift integration code (direct SDK API and MAX dashboard setup) does not change when switching pods. Only the video playback engine and minimum iOS version differ.

## Requirements

- **AppLovin MAX SDK** 13.x (pulled transitively as `~> 13.2`, i.e. `>= 13.2.0` and `< 14.0`)
- **Xcode** 15+, Swift 5.9+
- MAX **Adapter Class Name:** `ALBidinfluenceMediationAdapter`
- Bidinfluence **Placement ID** in MAX **App ID**

## Installation

### Modern (`BidinfluenceSDKAppLovin`, iOS 15+)

```ruby
platform :ios, '15.0'
use_frameworks!

source 'https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS.git'
source 'https://cdn.cocoapods.org/'

target 'YourApp' do
  pod 'BidinfluenceSDKAppLovin', '1.0.0'
end
```

### Legacy (`BidinfluenceSDKAppLovinLegacy`, iOS 14+)

```ruby
platform :ios, '14.0'
use_frameworks!

source 'https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS.git'
source 'https://cdn.cocoapods.org/'

target 'YourApp' do
  pod 'BidinfluenceSDKAppLovinLegacy', '1.0.0'
end
```

```bash
pod install --repo-update
```

Open the generated `.xcworkspace` in Xcode.

See also [`Podfile.example`](../Podfile.example) (modern) and [`Podfile.legacy.example`](../Podfile.legacy.example) (legacy).

---

## Integration A — AppLovin MAX (recommended for mediation)

Use this path when ads are loaded through MAX waterfall (`MAAdView`, `MAInterstitialAd`, `MARewardedAd`).

### 1. MAX Dashboard

Follow [Integrating custom SDK networks](https://support.axon.ai/en/max/mediated-network-guides/integrating-custom-sdk-networks/):

1. **MAX → Mediation → Manage → Networks → Add Custom Network**
   - Type: **SDK**
   - Name: **Bidinfluence**
   - **iOS Adapter Class Name:** `ALBidinfluenceMediationAdapter`
2. **MAX → Ad Units** — enable **Bidinfluence** on each ad unit (banner, MREC, interstitial, rewarded).
3. Configure Bidinfluence on each ad unit (see **MAX parameters** below — same model as [Android](https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-Android)).

| Field | Value |
|---|---|
| **iOS Adapter Class Name** | `ALBidinfluenceMediationAdapter` |
| **`app_id` (Server Parameters)** | Bidinfluence **application / init** identifier (optional on iOS; required on Android) |
| **Placement ID** | Bidinfluence **placement** id for that MAX ad unit (used in SSP `id` / `placementId`) |

> **Android parity:** ad requests use MAX **Placement ID**, not `app_id`. If you set `app_id` in server parameters (as on Android), it must **not** replace the per-ad-unit placement id.

**Optional server parameters** (network or ad unit level):

| Parameter | Description |
|---|---|
| `request_authority` / `ssp_host` | SSP host override (`host` or `host:port`) |
| `enable_logging` / `enableLogging` | `true` / `false` — Bidinfluence log output (default: MAX test mode). When `true`, all Bidinfluence diagnostics are duplicated under the **`BidinfluenceMAX`** console tag. |
| `enable_debug_mode` / `enableDebugMode` / `debug` | `true` / `false` — verbose diagnostics incl. device info and WebView navigation (default: MAX test mode) |
| `user_id` / `userId` | Publisher user id for postback attribution |
| `auto_close` / `autoClose` | `true` / `false`, default `false` — close fullscreen video immediately after linear playback |

### 2. Initialize AppLovin MAX

You do **not** need `BidinfluenceSDK.initialize(...)` for standard MAX mediation — the adapter initializes the Bidinfluence runtime when MAX loads the custom network.

```swift
import AppLovinSDK

let initConfig = ALSdkInitializationConfiguration(sdkKey: "YOUR_SDK_KEY") { builder in
    builder.mediationProvider = ALMediationProviderMAX
}
ALSdk.shared().initialize(with: initConfig) { _ in
    // MAX ready — load ads with standard MAX APIs
}
```

### 3. Load and show ads

Use your usual MAX APIs. The adapter handles Bidinfluence load/show internally.

```swift
import AppLovinSDK

// Banner / MREC
let bannerView = MAAdView(adUnitIdentifier: "YOUR_BANNER_AD_UNIT_ID")
bannerView.delegate = self
bannerView.loadAd()

// Interstitial
let interstitial = MAInterstitialAd(adUnitIdentifier: "YOUR_INTERSTITIAL_AD_UNIT_ID")
interstitial.delegate = self
interstitial.load()
// interstitial.show() when ready

// Rewarded
let rewarded = MARewardedAd.shared(withAdUnitIdentifier: "YOUR_REWARDED_AD_UNIT_ID")
rewarded.delegate = self
rewarded.load()
// rewarded.show() when ready
```

### 4. Verify

- Open **Mediation Debugger** from the AppLovin SDK.
- Confirm **Bidinfluence** appears in the waterfall for your ad units.
- When Bidinfluence wins, logs show `network=Bidinfluence`.
- For Bidinfluence request URLs and SSP responses, filter device logs by **`BidinfluenceMAX`** (set `enable_logging=true` in MAX server parameters if not using test mode). See [Publisher logging](#publisher-logging-bidinfluencemax) below.

### Publisher logging (`BidinfluenceMAX`)

All Bidinfluence MAX adapter and banner/image network diagnostics are written to a **single console tag** so publishers can filter Xcode / `log` output without reading the full SDK stream.

#### Enable logging

**AppLovin MAX (recommended)** — add to Bidinfluence custom network or ad unit **Server parameters**:

| Parameter | Value |
|-----------|--------|
| `enable_logging` | `true` |

Optional verbose device / WebView details:

| Parameter | Value |
|-----------|--------|
| `enable_debug_mode` | `true` |

When MAX **test mode** is on and these parameters are omitted, logging defaults to **on** (same as test ads).

**Direct Bidinfluence SDK** (no MAX):

```swift
let config = SDKConfig.Builder()
    .enableLogging(true)
    .enableDebugMode(false) // set true for device info + WebView navigation
    .build()
BidinfluenceSDK.initialize(config: config)
```

#### Console filter

In **Xcode → Debug area → Console**, filter by:

```
BidinfluenceMAX
```

On device via Terminal:

```bash
log stream --predicate 'eventMessage CONTAINS "BidinfluenceMAX"'
```

#### Expected log lines (banner / MREC / leader)

When Bidinfluence wins a MAX AdView auction:

```
[BidinfluenceMAX] load BANNER placementId=YOUR_PLACEMENT …
[BidinfluenceMAX] Loading image/banner view for placement YOUR_PLACEMENT
[BidinfluenceMAX] Built image ad URL: https://…
[BidinfluenceMAX] Sending GET request to: https://…
[BidinfluenceMAX] SSP round-trip: 1.234s (timeout limit 10s)
[BidinfluenceMAX] Response code: 200
[BidinfluenceMAX] adView loading placementId=YOUR_PLACEMENT
[BidinfluenceMAX] adView loaded placementId=YOUR_PLACEMENT
[BidinfluenceMAX] adView displayed placementId=YOUR_PLACEMENT
[BidinfluenceMAX] Rendering HTML markup for placement YOUR_PLACEMENT
```

On failure:

```
[BidinfluenceMAX] Ad request failed (image) placement=… code=… message=…
[BidinfluenceMAX] adView failed placementId=… code=… message=…
```

#### Interstitial / rewarded (video)

```
[BidinfluenceMAX] load INTERSTITIAL placementId=… 
```

(video path uses `Logger.videoAd` — filter `BidinfluenceMAX` for URL/network lines; video player lines use `🎥 VideoAd` prefix)

#### Disable logging in production

Omit `enable_logging` and ensure MAX test mode is off — Bidinfluence logs are **silent** unless explicitly enabled.

### Supported MAX formats

| Format | Supported |
|---|---|
| Banner | yes |
| MREC / Leader | yes |
| Interstitial (video) | yes |
| Rewarded (video) | yes |
| Native | **no** — use direct SDK API (see [Main README](../README.md#integration-b--direct-bidinfluence-sdk)) |

### MAX adapter behavior

- Interstitial and rewarded use the **video** Bidinfluence path:
  - **`BidinfluenceSDKAppLovin`** — Google IMA VAST playback
  - **`BidinfluenceSDKAppLovinLegacy`** — AVPlayer VAST playback (no Google IMA)
- Load caches the Bidinfluence response; show presents from cache (no second network request).
- **Banner, MREC, and leader** use **`BidinfluenceSDK.getImageAdView`** (same as [Android MAX adapter](https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-Android)); MAX controls slot size — not `getBannerAdView` / screen attach APIs.
- `BidinfluenceSDK.setDisplayViewController(_:)` is called with MAX’s presenter before show/load.
- Signal collection via `MASignalProvider` (no device identifiers or PII).
- Ad failures use stable codes from `AdErrorCode` (e.g. **204** = no fill). See [docs/errors.md](../docs/errors.md).

---

## Integration B — Direct Bidinfluence SDK

Use this path when you call Bidinfluence APIs directly (`getBannerAdView`, `showVideoAd`, `getNativeAdView`, etc.) without MAX mediation.

See the full guide in the [Main README — Direct SDK integration](../README.md#integration-b--direct-bidinfluence-sdk).

You can use **both** paths in the same app: initialize Bidinfluence early for direct ads, and use MAX for mediated ads.

---

## Limitations

### Both pods

- **Native MAX** is not supported. Native ads require the direct SDK API.
- OpenRTB 2.6-style podded video response parsing is not implemented in this package.

### Legacy pod only (`BidinfluenceSDKAppLovinLegacy`)

- No Google IMA; VPAID and IMA-only features are not supported.
- `BidinfluenceSDK.getIMAVideoAdView` is not available.
- `BidinfluenceSDK.configureVideoPlayer` IMA options do not apply.
- MP4 progressive media and supported VAST inline/wrapper flows only.

## Sample apps

| App | Pod | Notes |
| --- | --- | --- |
| Sibling `BidinfluenceSDKAppLovinTestApp` | `BidinfluenceSDKAppLovin` / `BidinfluenceSDKAppLovinLegacy` | Recommended publisher QA (outside this repo) |
| Local `:path` pod in your app | either pod | Smoke-test before integrating |

In-repo `testApp*` / `legacyIntegration/` projects are gitignored and kept for local development only.

Native MAX is not supported by the adapter in this release.
