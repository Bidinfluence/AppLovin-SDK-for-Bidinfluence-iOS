# ``BidinfluenceSDK``

A lightweight iOS SDK for displaying image, video, and native ads with optional consent handling. Mirrors the Android API for easy cross‑platform integration.

## Overview

- Initialize once with `SDKConfig`
- Optional consent flow (GDPR/CCPA)
- Show ads or obtain embeddable views
- Manual ad positioning override

## Quick Start

### Initialize

```swift
import BidinfluenceSDK

let config = SDKConfig.Builder()
    .enableLogging(true)
    .enableDebugMode(false)
    .adRequestAuthority("ssp-bcc-ads.com")
    .defaultAdTimeout(30_000)
    .defaultAdPosition(.unknown)
    .build()

BidinfluenceSDK.initialize(config: config)
```

`adRequestAuthority` accepts a host or host:port. Do not pass a full URL with query parameters; the SDK always builds requests as `https://<authority>/sdk`.

### Show an Image Ad

```swift
class MyAdDelegate: AdCallback {
    func onAdLoading(_ placementId: String) {}
    func onAdLoaded(_ placementId: String) {}
    func onAdDisplayed(_ placementId: String) {}
    func onAdClicked(_ placementId: String) {}
    func onAdClosed(_ placementId: String) {}
    func onAdFailed(_ placementId: String, errorCode: Int, errorMessage: String) {}
}

let callback = MyAdDelegate()
BidinfluenceSDK.showImageAd("23090", callback)
```

### Get an Ad View

```swift
let view = BidinfluenceSDK.getImageAdView("23090", callback)
```

### Video and Native

```swift
BidinfluenceSDK.showVideoAd("23092", callback)
BidinfluenceSDK.showRewardedAd("23091", callback)
BidinfluenceSDK.showSkippableVideoAd("23092", "Install Now", callback)
let nativeView = BidinfluenceSDK.getNativeAdView("20214", callback)
```

## Ad Positioning

- Response-based position is honored when available
- Manual override:

```swift
BidinfluenceSDK.setAdPosition(.header)
let effective = BidinfluenceSDK.getEffectiveAdPosition()
```

Positions:
- `.unknown`, `.aboveTheFold`, `.dependOnScreenSize`, `.belowTheFold`, `.header`, `.footer`, `.sidebar`, `.fullScreen`

## Consent (Stubbed)

```swift
BidinfluenceSDK.requestConsentInfoUpdate(callback: self)
// In callback, if required, present form
BidinfluenceSDK.showConsentForm(self)
```

Helpers:

```swift
_ = BidinfluenceSDK.isConsentRequired()
_ = BidinfluenceSDK.hasAdsConsent()
_ = BidinfluenceSDK.hasAnalyticsConsent()
_ = BidinfluenceSDK.getConsentStatusSummary()
```

## NativeAdView customization

```swift
let nativeView = NativeAdView()
nativeView.setCTAText("Shop Now")
nativeView.setCustomStyle(.white, .black, .systemBlue)
nativeView.setCTAButton("Install", .systemBlue, .white)
```

## Cleanup

```swift
BidinfluenceSDK.cleanup()
```