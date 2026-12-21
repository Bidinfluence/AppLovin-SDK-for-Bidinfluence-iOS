# Release 1.0.0

First Bidinfluence iOS AppLovin MAX adapter release.

## What changed in 1.0.0

- Product, packages, modules, and adapter names are **Bidinfluence**.
- SDK and both CocoaPods are version **1.0.0**.
- MAX adapter class: `ALBidinfluenceMediationAdapter`.
- Modern pod `BidinfluenceSDKAppLovin` targets iOS 15+ with Google IMA.
- Legacy pod `BidinfluenceSDKAppLovinLegacy` targets iOS 14+ with AVPlayer VAST.

## Release checklist

1. Confirm `Constants.sdkVersion` and root `.podspec` files are **1.0.0**.
2. Update `CHANGELOG.md`, `README.md`, `applovin-adapter/README.md`.
3. Run `./scripts/sync-cocoapods-spec.sh` (creates `BidinfluenceSDKAppLovin/1.0.0/` and `BidinfluenceSDKAppLovinLegacy/1.0.0/`).
4. **Commit** on `main`, including both `1.0.0` spec folders.
5. **Tag and push** — `git tag v1.0.0 && git push origin main && git push origin v1.0.0`

## Integrator install

```ruby
pod 'BidinfluenceSDKAppLovin', '1.0.0'
# or
pod 'BidinfluenceSDKAppLovinLegacy', '1.0.0'
```

```bash
pod install --repo-update
```

MAX adapter class: `ALBidinfluenceMediationAdapter`.
