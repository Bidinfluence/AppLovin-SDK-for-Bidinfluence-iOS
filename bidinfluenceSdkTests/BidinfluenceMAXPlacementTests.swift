import XCTest
@testable import BidinfluenceSDKAppLovin

final class BidinfluenceMAXPlacementTests: XCTestCase {
    func testPrefersThirdPartyPlacementIdOverServerAppId() {
        XCTAssertEqual(
            resolveBidinfluencePlacementId(thirdPartyPlacementId: "21978", serverAppId: "publisher-init-app-id"),
            "21978"
        )
    }

    func testUsesThirdPartyPlacementIdWhenServerAppIdMissing() {
        XCTAssertEqual(
            resolveBidinfluencePlacementId(thirdPartyPlacementId: "21488", serverAppId: nil),
            "21488"
        )
    }

    func testFallsBackToServerAppIdOnlyWhenPlacementIdEmpty() {
        XCTAssertEqual(
            resolveBidinfluencePlacementId(thirdPartyPlacementId: "", serverAppId: "legacy-only"),
            "legacy-only"
        )
    }

    func testTrimsWhitespaceFromPlacementId() {
        XCTAssertEqual(
            resolveBidinfluencePlacementId(thirdPartyPlacementId: "  21980  ", serverAppId: "init-id"),
            "21980"
        )
    }
}
