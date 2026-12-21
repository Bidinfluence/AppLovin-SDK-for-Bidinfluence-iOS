import XCTest
@testable import BidinfluenceSDKAppLovin

final class BidinfluenceMAXLoggingTests: XCTestCase {
    func testDefaultsToTestingFlagsWhenServerParamsMissing() {
        let flags = resolveBidinfluenceLoggingFlags(isTesting: true, serverParameters: [:])
        XCTAssertTrue(flags.enableLogging)
        XCTAssertTrue(flags.enableDebugMode)
    }

    func testDefaultsToOffWhenNotTestingAndNoServerParams() {
        let flags = resolveBidinfluenceLoggingFlags(isTesting: false, serverParameters: [:])
        XCTAssertFalse(flags.enableLogging)
        XCTAssertFalse(flags.enableDebugMode)
    }

    func testExplicitEnableLoggingOverridesTestingOff() {
        let flags = resolveBidinfluenceLoggingFlags(
            isTesting: false,
            serverParameters: ["enable_logging": "true"]
        )
        XCTAssertTrue(flags.enableLogging)
        XCTAssertFalse(flags.enableDebugMode)
    }

    func testExplicitDisableDebugOverridesTestingOn() {
        let flags = resolveBidinfluenceLoggingFlags(
            isTesting: true,
            serverParameters: ["enable_debug_mode": "false"]
        )
        XCTAssertTrue(flags.enableLogging)
        XCTAssertFalse(flags.enableDebugMode)
    }

    func testCamelCaseAndDebugAliasKeys() {
        let flags = resolveBidinfluenceLoggingFlags(
            isTesting: false,
            serverParameters: [
                "enableLogging": "1",
                "debug": "yes"
            ]
        )
        XCTAssertTrue(flags.enableLogging)
        XCTAssertTrue(flags.enableDebugMode)
    }
}
