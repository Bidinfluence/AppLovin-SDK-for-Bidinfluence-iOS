import Testing
import UIKit
#if SWIFT_PACKAGE
@testable import BidinfluenceSDKAppLovin
#else
@testable import BidinfluenceSDK
#endif

struct bidinfluenceSdkTests {
    final class Delegate: AdCallback, ConsentCallback {
        var consentInfoUpdated = false
        var adLoaded = false

        func onAdLoading(_ placementId: String) {}
        func onAdLoaded(_ placementId: String) { adLoaded = true }
        func onAdDisplayed(_ placementId: String) {}
        func onAdClicked(_ placementId: String) {}
        func onAdClosed(_ placementId: String) {}
        func onAdFailed(_ placementId: String, errorCode: Int, errorMessage: String) {}

        func onConsentInfoUpdated() { consentInfoUpdated = true }
        func onConsentInfoUpdateFailed(_ error: Error) {}
        func onConsentFormShown() {}
        func onConsentFormError(_ error: Error) {}
        func onConsentGranted() {}
        func onConsentDenied() {}
        func onConsentNotRequired() {}
        func onConsentStatusChanged(_ hasConsent: Bool) {}
    }

    @Test(.disabled("Requires host UIViewController and live SSP"))
    func initializeAndShow() async throws {
        let config = SDKConfig.Builder()
            .enableLogging(true)
            .enableDebugMode(true)
            .defaultAdTimeout(1_000)
            .defaultAdPosition(.unknown)
            .build()

        BidinfluenceSDK.initialize(config: config)
        #expect(BidinfluenceSDK.isInitialized())

        let delegate = Delegate()
        BidinfluenceSDK.requestConsentInfoUpdate(callback: delegate)
        try await Task.sleep(nanoseconds: 200_000_000)
        #expect(delegate.consentInfoUpdated)

        BidinfluenceSDK.showImageAd("23090", delegate)
        try await Task.sleep(nanoseconds: 200_000_000)
        #expect(delegate.adLoaded)

        let v1 = BidinfluenceSDK.getImageAdView("23090", delegate)
        #expect((v1 as UIView?) != nil)
        let v2 = BidinfluenceSDK.getVideoAdView("23092", delegate)
        #expect((v2 as UIView?) != nil)
        let v3 = BidinfluenceSDK.getNativeAdView("20214", delegate)
        #expect((v3 as UIView?) != nil)

        BidinfluenceSDK.cleanup()
        #expect(!BidinfluenceSDK.isInitialized())
    }
}
