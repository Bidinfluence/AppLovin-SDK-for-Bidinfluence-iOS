import Foundation
import Testing
#if SWIFT_PACKAGE
@testable import BidinfluenceSDKAppLovin
#else
@testable import BidinfluenceSDK
#endif

struct BidinfluenceMAXPrivacyTests {
    @Test func nilFlagsStayUnset() {
        let signals = resolveBidinfluencePrivacySignals(
            hasUserConsent: nil,
            doNotSell: nil,
            isAgeRestrictedUser: nil
        )
        #expect(signals.hasUserConsent == nil)
        #expect(signals.doNotSell == nil)
        #expect(signals.isAgeRestrictedUser == nil)
    }

    @Test func numericFlagsMapToBools() {
        let signals = resolveBidinfluencePrivacySignals(
            hasUserConsent: NSNumber(value: false),
            doNotSell: NSNumber(value: true),
            isAgeRestrictedUser: NSNumber(value: true)
        )
        #expect(signals.hasUserConsent == false)
        #expect(signals.doNotSell == true)
        #expect(signals.isAgeRestrictedUser == true)
    }

    @Test func explicitConsentDoesNotInventTcfOrUspStrings() {
        BidinfluenceSDK.cleanup()
        let config = SDKConfig.Builder()
            .enableLogging(false)
            .hasUserConsent(false)
            .doNotSell(true)
            .isAgeRestrictedUser(true)
            .build()
        BidinfluenceSDK.initialize(config: config)
        defer {
            UserDefaults.standard.removeObject(forKey: ConsentManager.tcStringKey)
            UserDefaults.standard.removeObject(forKey: ConsentManager.usPrivacyKey)
            UserDefaults.standard.removeObject(forKey: ConsentManager.gdprAppliesKey)
            BidinfluenceSDK.cleanup()
        }

        #expect(ConsentManager.tcString() == nil)
        #expect(ConsentManager.usPrivacyString() == nil)
        #expect(ConsentManager.coppaValue() == "1")
        #expect(ConsentManager.shouldLimitTracking())
    }

    @Test func userDefaultsTcfAndUspAreReadUntilOverridden() {
        BidinfluenceSDK.cleanup()
        UserDefaults.standard.set("CPxxxx", forKey: ConsentManager.tcStringKey)
        UserDefaults.standard.set(1, forKey: ConsentManager.gdprAppliesKey)
        UserDefaults.standard.set("1YNN", forKey: ConsentManager.usPrivacyKey)
        BidinfluenceSDK.initialize(config: SDKConfig.Builder().enableLogging(false).build())
        defer {
            UserDefaults.standard.removeObject(forKey: ConsentManager.tcStringKey)
            UserDefaults.standard.removeObject(forKey: ConsentManager.usPrivacyKey)
            UserDefaults.standard.removeObject(forKey: ConsentManager.gdprAppliesKey)
            BidinfluenceSDK.cleanup()
        }

        #expect(ConsentManager.gdprApplies() == "1")
        #expect(ConsentManager.tcString() == "CPxxxx")
        #expect(ConsentManager.usPrivacyString() == "1YNN")
        #expect(ConsentManager.usPrivacyOptsOutOfSale("1YNN") == false)
        #expect(ConsentManager.usPrivacyOptsOutOfSale("1YYN"))

        BidinfluenceSDK.setHasUserConsent(true)
        BidinfluenceSDK.setDoNotSell(false)
        BidinfluenceSDK.setAgeRestrictedUser(false)
        #expect(ConsentManager.hasUserConsent() == true)
        #expect(ConsentManager.doNotSell() == false)
        #expect(ConsentManager.coppaValue() == "0")
        #expect(ConsentManager.tcString() == "CPxxxx")
    }

    @Test func deniedConsentOmitsIfaAndForcesDoNotTrack() {
        BidinfluenceSDK.cleanup()
        BidinfluenceSDK.initialize(config: SDKConfig.Builder().enableLogging(false).hasUserConsent(false).build())
        defer { BidinfluenceSDK.cleanup() }

        let url = URLBuilder.buildAdRequestURL(
            base: "https://ssp-bcc-ads.com/sdk",
            placementId: "21488",
            adType: .video,
            position: .fullScreen,
            timeoutMs: 8000,
            debug: false
        )
        let items = URLComponents(url: url!, resolvingAgainstBaseURL: false)?.queryItems ?? []
        #expect(items.contains { $0.name == "ifa" } == false)
        #expect(items.first { $0.name == "dnt" }?.value == "1")
    }

    @Test func loggingStaysOffUnlessTestingOrServerParam() {
        #expect(SDKConfig.Builder().build().enableLogging == false)
        let off = resolveBidinfluenceLoggingFlags(isTesting: false, serverParameters: [:])
        #expect(off.enableLogging == false)
        let testing = resolveBidinfluenceLoggingFlags(isTesting: true, serverParameters: [:])
        #expect(testing.enableLogging == true)
        let forced = resolveBidinfluenceLoggingFlags(isTesting: false, serverParameters: ["enable_logging": "true"])
        #expect(forced.enableLogging == true)
    }
}
