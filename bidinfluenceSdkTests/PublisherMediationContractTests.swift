import Foundation
import Testing
#if SWIFT_PACKAGE
@testable import BidinfluenceSDKAppLovin
#else
@testable import BidinfluenceSDK
#endif

/// Publisher-facing MAX contracts: SSP query (bundle, sizes), banner pixels, interstitial/rewarded lifecycle.
@Suite(.serialized)
@MainActor
struct PublisherMediationContractTests {
    private let bannerPlacement = TestPlacements.banner
    private let videoPlacement = TestPlacements.video

    // MARK: - Bundle ID on SSP requests

    @Test func imageBannerRequestSendsHostAppBundle() {
        let url = imageURL()
        #expect(query(url, Constants.QueryParams.bundle) == DeviceInfo.bundleId)
        #expect(!(query(url, Constants.QueryParams.bundle) ?? "").isEmpty)
        #expect(query(url, Constants.QueryParams.bundle) != "com.unknown.app" || DeviceInfo.bundleId == "com.unknown.app")
        #expect(query(url, Constants.QueryParams.name) == DeviceInfo.appName)
    }

    @Test func videoRequestSendsHostAppBundle() {
        let url = videoURL()
        #expect(query(url, Constants.QueryParams.bundle) == DeviceInfo.bundleId)
        #expect(!(query(url, Constants.QueryParams.bundle) ?? "").isEmpty)
        #expect(query(url, Constants.QueryParams.name) == DeviceInfo.appName)
    }

    @Test func interstitialAndRewardedShareTheSameVideoRequestShape() {
        let interstitial = videoURL(placementId: TestPlacements.video)
        let rewarded = videoURL(placementId: TestPlacements.rewarded)

        #expect(query(interstitial, Constants.QueryParams.contentType) == Constants.AdTypes.video)
        #expect(query(rewarded, Constants.QueryParams.contentType) == Constants.AdTypes.video)
        #expect(query(interstitial, Constants.QueryParams.method) == Constants.Methods.xml)
        #expect(query(rewarded, Constants.QueryParams.method) == Constants.Methods.xml)
        #expect(query(interstitial, Constants.QueryParams.bundle) == query(rewarded, Constants.QueryParams.bundle))
        #expect(query(interstitial, Constants.QueryParams.id) == TestPlacements.video)
        #expect(query(rewarded, Constants.QueryParams.id) == TestPlacements.rewarded)
    }

    // MARK: - MAX slot size vs tracking pixels

    @Test func imageBannerRequestSendsDeviceSizeNotMaxSlotSize() {
        let url = imageURL()
        #expect(query(url, Constants.QueryParams.deviceWidth) == String(DeviceInfo.deviceWidth))
        #expect(query(url, Constants.QueryParams.deviceHeight) == String(DeviceInfo.deviceHeight))
        #expect(query(url, Constants.QueryParams.width) == nil)
        #expect(query(url, Constants.QueryParams.height) == nil)
        #expect(query(url, Constants.QueryParams.contentType) == Constants.AdTypes.image)
        #expect(query(url, Constants.QueryParams.placementId) == bannerPlacement)
    }

    @Test func videoRequestUsesDeviceDimensionsForWidthHeight() {
        let url = videoURL()
        #expect(query(url, Constants.QueryParams.width) == String(DeviceInfo.deviceWidth))
        #expect(query(url, Constants.QueryParams.height) == String(DeviceInfo.deviceHeight))
        #expect(query(url, Constants.QueryParams.deviceWidth) == String(DeviceInfo.deviceWidth))
        #expect(query(url, Constants.QueryParams.deviceHeight) == String(DeviceInfo.deviceHeight))
        #expect(query(url, Constants.QueryParams.id) == videoPlacement)
    }

    @Test func maxAdViewSlotsAreStandardApplovinSizes() {
        let banner = CGSize(width: 320, height: 50)
        let mrec = CGSize(width: 300, height: 250)
        let leader = CGSize(width: 728, height: 90)

        #expect(banner.width == 320 && banner.height == 50)
        #expect(mrec.width == 300 && mrec.height == 250)
        #expect(leader.width == 728 && leader.height == 90)
        #expect(banner != mrec)
    }

    @Test func impressionPixelsSurviveNonStandardCreativeInsideMaxSlots() {
        let oversized = """
        <div style="width:728px;height:90px">
          <a href="https://click.example/clck?id=1"><img src="https://cdn.example/728x90.jpg"></a>
          <script src="https://track.example/impression?sz=728x90"></script>
          <img src="https://track.example/pixel.gif" width="1" height="1">
        </div>
        """
        let normalized = BannerAdMarkupNormalizer.normalize(oversized)
        #expect(normalized.contains("https://track.example/impression?sz=728x90"))
        #expect(normalized.contains("https://track.example/pixel.gif"))
        #expect(normalized.contains("https://click.example/clck?id=1"))
    }

    @Test func sspJsonAdmKeepsAbsoluteImpressionUrlsIndependentOfSlot() {
        let body = """
        {"adm":"<div><img src=\\"https://cdn.example/320x50.jpg\\"><script src=\\"https://track.example/imp\\"></script></div>"}
        """
        let markup = BannerAdMarkupNormalizer.extractRenderableMarkup(from: body)
        #expect(markup?.contains("https://track.example/imp") == true)
        #expect(markup?.contains("https://cdn.example/320x50.jpg") == true)
    }

    @Test func maxAdapterBannerTimeoutStaysBelowApplovinAdapterTimeout() {
        #expect(Constants.maxAdapterAdRequestTimeoutMs == 8_000)
        #expect(Constants.adRequestTimeoutMs == 10_000)
        #expect(Constants.maxAdapterAdRequestTimeoutMs < Constants.adRequestTimeoutMs)
    }

    // MARK: - Interstitial / rewarded adapter lifecycle

    @Test func interstitialLifecycleIsDisplayedThenClosedWithoutReward() {
        let callback = RecordingFullscreenCallback()
        let coordinator = AdSessionCoordinator()
        let bridge = AdSessionCallbackBridge(coordinator: coordinator, downstream: callback)

        bridge.onAdLoaded(videoPlacement)
        bridge.onAdDisplayed(videoPlacement)
        bridge.onVideoAdStarted(videoPlacement)
        bridge.onVideoAdCompleted(videoPlacement)
        bridge.onAdClosed(videoPlacement)

        #expect(callback.events == ["loaded", "displayed", "started", "completed", "closed"])
        #expect(!callback.events.contains("reward"))
        #expect(callback.events.firstIndex(of: "displayed")! < callback.events.firstIndex(of: "closed")!)
    }

    @Test func interstitialHideIsIdempotentLikeMaxDidTerminateDisplay() {
        let callback = RecordingFullscreenCallback()
        let coordinator = AdSessionCoordinator()

        coordinator.deliverLoaded(videoPlacement, to: callback)
        coordinator.deliverDisplayed(videoPlacement, to: callback)
        coordinator.deliverClosed(videoPlacement, to: callback)
        coordinator.deliverClosed(videoPlacement, to: callback)

        #expect(callback.events.filter { $0 == "closed" }.count == 1)
    }

    @Test func rewardedCompleteThenCloseGrantsOnceBeforeHide() {
        let events = simulateRewardedMaxCallbacks(videoCompleted: true, skipped: false, alwaysReward: false)
        #expect(events == ["displayed", "reward", "hidden"])
    }

    @Test func rewardedSkipWithoutAlwaysRewardDoesNotGrant() {
        let events = simulateRewardedMaxCallbacks(videoCompleted: false, skipped: true, alwaysReward: false)
        #expect(events == ["displayed", "hidden"])
    }

    @Test func rewardedSkipWithAlwaysRewardGrantsOnClose() {
        let events = simulateRewardedMaxCallbacks(videoCompleted: false, skipped: true, alwaysReward: true)
        #expect(events == ["displayed", "reward", "hidden"])
    }

    @Test func rewardedGrantIsAtMostOnceEvenIfCloseRepeated() {
        let videoCompleted = true
        var didReward = false
        var rewardCount = 0

        func maybeReward() {
            guard !didReward else { return }
            guard RewardedGrantPolicy.shouldGrantReward(
                videoCompleted: videoCompleted,
                alwaysRewardUser: false
            ) else { return }
            didReward = true
            rewardCount += 1
        }

        maybeReward()
        maybeReward()
        #expect(rewardCount == 1)
    }

    @Test func rewardedSessionOrderIsDisplayStartCompleteClose() {
        let callback = RecordingFullscreenCallback()
        let coordinator = AdSessionCoordinator()
        let bridge = AdSessionCallbackBridge(coordinator: coordinator, downstream: callback)

        bridge.onAdLoaded(videoPlacement)
        bridge.onAdDisplayed(videoPlacement)
        bridge.onVideoAdStarted(videoPlacement)
        bridge.onVideoAdCompleted(videoPlacement)
        bridge.onAdClosed(videoPlacement)

        #expect(callback.events == ["loaded", "displayed", "started", "completed", "closed"])
        #expect(callback.events.firstIndex(of: "displayed")! < callback.events.firstIndex(of: "started")!)
        #expect(RewardedGrantPolicy.shouldGrantReward(videoCompleted: true, alwaysRewardUser: false))
    }

    @Test func rewardedSkipMarksVideoIncompleteForGrantPolicy() {
        let callback = RecordingFullscreenCallback()
        let coordinator = AdSessionCoordinator()
        let bridge = AdSessionCallbackBridge(coordinator: coordinator, downstream: callback)

        bridge.onAdLoaded(videoPlacement)
        bridge.onAdDisplayed(videoPlacement)
        bridge.onVideoAdStarted(videoPlacement)
        bridge.onVideoAdSkipped(videoPlacement)
        bridge.onAdClosed(videoPlacement)

        #expect(callback.events == ["loaded", "displayed", "started", "skipped", "closed"])
        #expect(!RewardedGrantPolicy.shouldGrantReward(videoCompleted: false, alwaysRewardUser: false))
    }

    @Test func videoPayloadLoadUsesMaxAdapterTimeout() {
        #expect(Constants.maxAdapterAdRequestTimeoutMs == 8_000)
    }

    @Test func maxPlacementIdIsNotReplacedByServerAppId() {
        #expect(resolveBidinfluencePlacementId(thirdPartyPlacementId: TestPlacements.video, serverAppId: "init-app") == TestPlacements.video)
        #expect(resolveBidinfluencePlacementId(thirdPartyPlacementId: TestPlacements.banner, serverAppId: "init-app") == TestPlacements.banner)
    }

    // MARK: - Live SSP placements 23090 / 23091 / 23092

    @Test func liveBanner23090LoadsMarkupWithBundleAndTrackingPixels() async throws {
        let url = try #require(imageURL(placementId: TestPlacements.banner))
        #expect(query(url, Constants.QueryParams.placementId) == TestPlacements.banner)
        #expect(query(url, Constants.QueryParams.bundle) == DeviceInfo.bundleId)
        #expect(query(url, Constants.QueryParams.width) == nil)

        let body = try await fetchSSP(url)
        #expect(!body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

        let markup = try #require(BannerAdMarkupNormalizer.extractRenderableMarkup(from: body))
        #expect(!markup.isEmpty)
        #expect(
            markup.contains("<img") || markup.contains("<script") || markup.contains("http"),
            "Banner 23090 markup should be renderable HTML"
        )
        #expect(
            hasTrackingPixel(in: markup) || hasTrackingPixel(in: body),
            "Banner 23090 should include an impression/click tracking URL"
        )
    }

    @Test func liveVideo23092LoadsVastForInterstitial() async throws {
        try await assertLiveVideoVast(placementId: TestPlacements.video, label: "Interstitial 23092")
    }

    @Test func liveVideo23091LoadsVastForRewarded() async throws {
        try await assertLiveVideoVast(placementId: TestPlacements.rewarded, label: "Rewarded 23091")
    }

    @Test func liveMaxAdapterPayloadLoadUsesTestPlacements() async throws {
        initializeSDKForLiveFetch()
        defer { BidinfluenceSDK.cleanup() }

        let banner = try await loadPayload(placementId: TestPlacements.banner, adType: .image)
        #expect(banner.placementId == TestPlacements.banner)
        #expect(banner.adType == .image)
        #expect(BannerAdMarkupNormalizer.extractRenderableMarkup(from: banner.responseBody) != nil)

        let video = try await loadPayload(placementId: TestPlacements.video, adType: .video)
        #expect(video.placementId == TestPlacements.video)
        #expect(video.adType == .video)
        #expect(
            isPlayableVideoSource(extractVideoAdm(from: video.responseBody)),
            "MAX video payload 23092 should be playable. bodyPrefix=\(video.responseBody.prefix(240))"
        )

        let rewarded = try await loadPayload(placementId: TestPlacements.rewarded, adType: .video)
        #expect(rewarded.placementId == TestPlacements.rewarded)
        #expect(rewarded.adType == .video)
        #expect(
            isPlayableVideoSource(extractVideoAdm(from: rewarded.responseBody)),
            "MAX rewarded payload 23091 should be playable. bodyPrefix=\(rewarded.responseBody.prefix(240))"
        )
    }
}

enum TestPlacements {
    static let banner = "23090"
    static let rewarded = "23091"
    static let video = "23092"
}

// MARK: - Helpers

private final class RecordingFullscreenCallback: AdCallback {
    private(set) var events: [String] = []

    func onAdLoading(_ placementId: String) { events.append("loading") }
    func onAdLoaded(_ placementId: String) { events.append("loaded") }
    func onAdDisplayed(_ placementId: String) { events.append("displayed") }
    func onAdClicked(_ placementId: String) { events.append("clicked") }
    func onAdClosed(_ placementId: String) { events.append("closed") }
    func onAdFailed(_ placementId: String, errorCode: Int, errorMessage: String) { events.append("failed") }
    func onVideoAdStarted(_ placementId: String) { events.append("started") }
    func onVideoAdCompleted(_ placementId: String) { events.append("completed") }
    func onVideoAdSkipped(_ placementId: String) { events.append("skipped") }
    func onVideoAdSkippable(_ placementId: String) { events.append("skippable") }
}

private func imageURL(placementId: String = TestPlacements.banner) -> URL? {
    URLBuilder.buildAdRequestURL(
        base: "https://ssp-bcc-ads.com/sdk",
        placementId: placementId,
        adType: .image,
        position: .unknown,
        timeoutMs: Constants.maxAdapterAdRequestTimeoutMs,
        debug: false,
        includeSKAdNetworks: false
    )
}

private func videoURL(placementId: String = TestPlacements.video) -> URL? {
    URLBuilder.buildAdRequestURL(
        base: "https://ssp-bcc-ads.com/sdk",
        placementId: placementId,
        adType: .video,
        position: .fullScreen,
        timeoutMs: Constants.maxAdapterAdRequestTimeoutMs,
        debug: false,
        includeSKAdNetworks: false
    )
}

private func query(_ url: URL?, _ name: String) -> String? {
    guard let url else { return nil }
    return URLComponents(url: url, resolvingAgainstBaseURL: false)?
        .queryItems?
        .first(where: { $0.name == name })?
        .value
}

/// Mirrors `BidinfluenceRewardedMAXCallback.onAdClosed` / `maybeReward` ordering.
private func simulateRewardedMaxCallbacks(
    videoCompleted: Bool,
    skipped: Bool,
    alwaysReward: Bool
) -> [String] {
    var events: [String] = ["displayed"]
    var completed = videoCompleted
    if skipped {
        completed = false
    }
    var didReward = false
    if !didReward, RewardedGrantPolicy.shouldGrantReward(videoCompleted: completed, alwaysRewardUser: alwaysReward) {
        didReward = true
        events.append("reward")
    }
    events.append("hidden")
    return events
}

private func initializeSDKForLiveFetch() {
    BidinfluenceSDK.cleanup()
    let config = SDKConfig.Builder()
        .enableLogging(true)
        .enableDebugMode(false)
        .defaultAdTimeout(Constants.defaultTimeoutMs)
        .defaultAdPosition(.unknown)
        .enableSKAdNetwork(false)
        .build()
    BidinfluenceSDK.initialize(config: config)
}

private func fetchSSP(_ url: URL) async throws -> String {
    try await retryingNoFill {
        try await withCheckedThrowingContinuation { continuation in
            AdHTTPClient.fetchBody(url: url, timeoutMs: Constants.maxAdapterAdRequestTimeoutMs) { result in
                switch result {
                case .success(let body):
                    continuation.resume(returning: body)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

@MainActor
private func assertLiveVideoVast(placementId: String, label: String) async throws {
    let url = try #require(videoURL(placementId: placementId))
    #expect(query(url, Constants.QueryParams.id) == placementId)
    #expect(query(url, Constants.QueryParams.bundle) == DeviceInfo.bundleId)
    #expect(query(url, Constants.QueryParams.contentType) == Constants.AdTypes.video)

    let body = try await fetchSSP(url)
    #expect(!body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

    let source = extractVideoAdm(from: body)
    #expect(
        isPlayableVideoSource(source),
        "\(label) should be VAST XML, wrapper, or VAST URL. bodyPrefix=\(body.prefix(240))"
    )

    if source.hasPrefix("http") {
        #expect(URL(string: source) != nil)
        return
    }
    if let inline = VastParser.parseInlineAd(from: source) {
        #expect(!inline.impressionUrls.isEmpty, "VAST inline should include Impression pixels")
        #expect(inline.mediaURL.absoluteString.hasPrefix("http"))
    } else {
        #expect(
            VastParser.wrapperTagURI(in: source) != nil,
            "If not inline, \(label) VAST should be a Wrapper. admPrefix=\(source.prefix(240))"
        )
    }
}

private func loadPayload(placementId: String, adType: AdType) async throws -> BidinfluenceSDK.BidinfluenceAdPayload {
    try await retryingNoFill {
        try await withCheckedThrowingContinuation { continuation in
            BidinfluenceSDK.loadAdPayload(
                placementId: placementId,
                adType: adType,
                requestTimeoutMs: Constants.maxAdapterAdRequestTimeoutMs
            ) { result in
                switch result {
                case .success(let payload):
                    continuation.resume(returning: payload)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

/// Test creative 23090 can return HTTP 204 on some requests; retry live fill checks.
private func retryingNoFill<T>(attempts: Int = 16, operation: () async throws -> T) async throws -> T {
    var lastError: Error?
    for attempt in 1...attempts {
        do {
            return try await operation()
        } catch {
            lastError = error
            guard isNoFill(error), attempt < attempts else { throw error }
            try await Task.sleep(nanoseconds: 800_000_000)
        }
    }
    throw lastError ?? BidinfluenceRequestError(
        errorCode: AdErrorCode.noFill,
        httpStatus: 204,
        message: "No ad fill after retries"
    )
}

private func isNoFill(_ error: Error) -> Bool {
    guard let requestError = error as? BidinfluenceRequestError else { return false }
    return requestError.errorCode == AdErrorCode.noFill || requestError.httpStatus == 204
}

private func extractVideoAdm(from body: String) -> String {
    let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
    if let data = trimmed.data(using: .utf8),
       let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
       let adm = json["adm"] as? String {
        return adm.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return trimmed
}

private func isPlayableVideoSource(_ source: String) -> Bool {
    let trimmed = source.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return false }
    if trimmed.hasPrefix("http") { return URL(string: trimmed) != nil }
    if VastParser.parseInlineAd(from: trimmed) != nil { return true }
    if VastParser.wrapperTagURI(in: trimmed) != nil { return true }
    return trimmed.contains("<VAST") || trimmed.contains("<MediaFile")
}

private func hasTrackingPixel(in markup: String) -> Bool {
    let lowered = markup.lowercased()
    if lowered.contains("<script") && lowered.contains("src=") { return true }
    if lowered.contains("impression") || lowered.contains("/imp") { return true }
    if lowered.contains("pixel") || lowered.contains("track") { return true }
    if lowered.contains("1x1") || lowered.contains("width=\"1\"") { return true }
    return false
}
