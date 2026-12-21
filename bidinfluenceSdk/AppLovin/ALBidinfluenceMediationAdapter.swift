import AppLovinSDK
import UIKit

// MARK: - Server parameter helpers

private enum BidinfluenceMAXParams {
    static let appId = "app_id"
    static let requestAuthority = "request_authority"
    static let sspHost = "ssp_host"
    static let userId = "user_id"
    static let userIdCamel = "userId"
    static let autoClose = "auto_close"
    static let autoCloseCamel = "autoClose"
    static let enableLogging = "enable_logging"
    static let enableLoggingCamel = "enableLogging"
    static let enableDebugMode = "enable_debug_mode"
    static let enableDebugModeCamel = "enableDebugMode"
    static let debug = "debug"
}

struct BidinfluenceMAXLoggingFlags: Equatable {
    let enableLogging: Bool
    let enableDebugMode: Bool
}

/// Resolves MAX server logging flags. Explicit server params override `isTesting` defaults.
func resolveBidinfluenceLoggingFlags(isTesting: Bool, serverParameters: [String: Any]) -> BidinfluenceMAXLoggingFlags {
    let enableLogging = readBooleanParameter(serverParameters, key: BidinfluenceMAXParams.enableLogging)
        ?? readBooleanParameter(serverParameters, key: BidinfluenceMAXParams.enableLoggingCamel)
        ?? isTesting
    let enableDebugMode = readBooleanParameter(serverParameters, key: BidinfluenceMAXParams.enableDebugMode)
        ?? readBooleanParameter(serverParameters, key: BidinfluenceMAXParams.enableDebugModeCamel)
        ?? readBooleanParameter(serverParameters, key: BidinfluenceMAXParams.debug)
        ?? isTesting
    return BidinfluenceMAXLoggingFlags(enableLogging: enableLogging, enableDebugMode: enableDebugMode)
}

struct BidinfluenceMAXPrivacySignals: Equatable {
    let hasUserConsent: Bool?
    let doNotSell: Bool?
    let isAgeRestrictedUser: Bool?
}

/// Maps MAX privacy NSNumber flags. `nil` means the publisher did not set the flag.
func resolveBidinfluencePrivacySignals(
    hasUserConsent: NSNumber?,
    doNotSell: NSNumber?,
    isAgeRestrictedUser: NSNumber?
) -> BidinfluenceMAXPrivacySignals {
    BidinfluenceMAXPrivacySignals(
        hasUserConsent: hasUserConsent?.boolValue,
        doNotSell: doNotSell?.boolValue,
        isAgeRestrictedUser: isAgeRestrictedUser?.boolValue
    )
}

private func applyPrivacySignals(from parameters: MAAdapterParameters) {
    let signals = resolveBidinfluencePrivacySignals(
        hasUserConsent: parameters.userConsent,
        doNotSell: parameters.doNotSell,
        isAgeRestrictedUser: ageRestrictedUserNumber(from: parameters)
    )
    BidinfluenceSDK.setHasUserConsent(signals.hasUserConsent)
    BidinfluenceSDK.setDoNotSell(signals.doNotSell)
    BidinfluenceSDK.setAgeRestrictedUser(signals.isAgeRestrictedUser)
    Logger.maxAdapter(
        "privacy hasUserConsent=\(signals.hasUserConsent.map { String($0) } ?? "nil") doNotSell=\(signals.doNotSell.map { String($0) } ?? "nil") ageRestricted=\(signals.isAgeRestrictedUser.map { String($0) } ?? "nil")"
    )
}

/// `isAgeRestrictedUser` is not on `MAAdapterParameters` in AppLovinSDK 13.2–13.6. Read it when present.
private func ageRestrictedUserNumber(from parameters: MAAdapterParameters) -> NSNumber? {
    guard let object = parameters as? NSObject else { return nil }
    let selector = NSSelectorFromString("isAgeRestrictedUser")
    guard object.responds(to: selector) else { return nil }
    return object.perform(selector)?.takeUnretainedValue() as? NSNumber
}

private func applyBidinfluenceLogging(from parameters: MAAdapterParameters) {
    let flags = resolveBidinfluenceLoggingFlags(
        isTesting: parameters.isTesting,
        serverParameters: parameters.serverParameters
    )
    Logger.configureLogging(enableLogging: flags.enableLogging, enableDebugMode: flags.enableDebugMode)
    if BidinfluenceSDK.isInitialized() {
        BidinfluenceSDK.setLoggingEnabled(flags.enableLogging, debugEnabled: flags.enableDebugMode)
    }
    Logger.maxAdapterDebug(
        "logging=\(flags.enableLogging) debug=\(flags.enableDebugMode) isTesting=\(parameters.isTesting)"
    )
    if flags.enableDebugMode {
        Logger.deviceInfo()
    }
}

private func logBidinfluenceAdLoad(
    format: String,
    placementId: String,
    serverAppId: String?,
    parameters: MAAdapterParameters
) {
    let authority = URLBuilder.normalizedAdRequestAuthority(
        from: (parameters.serverParameters[BidinfluenceMAXParams.requestAuthority] as? String)
            ?? (parameters.serverParameters[BidinfluenceMAXParams.sspHost] as? String)
    )
    Logger.maxAdapter(
        "load \(format) placementId=\(placementId) serverAppId=\(serverAppId ?? "nil") authority=\(authority)"
    )
}

private func readBooleanParameter(_ serverParameters: [String: Any], key: String) -> Bool? {
    guard let raw = serverParameters[key] else { return nil }
    if let value = raw as? Bool { return value }
    guard let text = raw as? String else { return nil }
    let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if ["true", "1", "yes"].contains(normalized) { return true }
    if ["false", "0", "no"].contains(normalized) { return false }
    return nil
}

private func bidinfluenceAutoClose(from serverParameters: [String: Any]) -> Bool {
    if let value = readBooleanParameter(serverParameters, key: BidinfluenceMAXParams.autoClose) { return value }
    if let value = readBooleanParameter(serverParameters, key: BidinfluenceMAXParams.autoCloseCamel) { return value }
    return false
}

private func bidinfluenceUserId(from serverParameters: [String: Any]) -> String? {
    if let userId = serverParameters[BidinfluenceMAXParams.userId] as? String,
       let normalized = SDKConfig.normalizeUserId(userId) {
        return normalized
    }
    if let userId = serverParameters[BidinfluenceMAXParams.userIdCamel] as? String,
       let normalized = SDKConfig.normalizeUserId(userId) {
        return normalized
    }
    return nil
}

/// Resolves the Bidinfluence placement id for ad requests.
/// Matches Android `BidinfluenceMediationAdapter`: MAX **Placement ID** (`thirdPartyAdPlacementIdentifier`) is the
/// SSP placement (`id` / `placementId`). Server `app_id` is for SDK init only, not ad load URLs.
func resolveBidinfluencePlacementId(thirdPartyPlacementId: String?, serverAppId: String?) -> String {
    let placement = (thirdPartyPlacementId ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    if !placement.isEmpty {
        return placement
    }
    // Legacy fallback when MAX Placement ID is empty (do not prefer app_id — that is the init app id on Android).
    let legacyAppId = (serverAppId ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return legacyAppId
}

private func bidinfluencePlacementId(from parameters: MAAdapterResponseParameters) -> String {
    let serverAppId = parameters.serverParameters[BidinfluenceMAXParams.appId] as? String
    return resolveBidinfluencePlacementId(
        thirdPartyPlacementId: parameters.thirdPartyAdPlacementIdentifier,
        serverAppId: serverAppId
    )
}

private func bidinfluenceSDKConfig(from parameters: MAAdapterParameters) -> SDKConfig {
    let serverParameters = parameters.serverParameters
    let rawAuthority = (serverParameters[BidinfluenceMAXParams.requestAuthority] as? String)
        ?? (serverParameters[BidinfluenceMAXParams.sspHost] as? String)
    let loggingFlags = resolveBidinfluenceLoggingFlags(
        isTesting: parameters.isTesting,
        serverParameters: serverParameters
    )
    var builder = SDKConfig.Builder()
        .enableLogging(loggingFlags.enableLogging)
        .enableDebugMode(loggingFlags.enableDebugMode)
        .defaultAdTimeout(Constants.defaultTimeoutMs)
        .defaultAdPosition(.unknown)
        .adRequestAuthority(rawAuthority)
        .enableSKAdNetwork(false)
    if let userId = bidinfluenceUserId(from: serverParameters) {
        builder = builder.userId(userId)
    }
    let privacy = resolveBidinfluencePrivacySignals(
        hasUserConsent: parameters.userConsent,
        doNotSell: parameters.doNotSell,
        isAgeRestrictedUser: ageRestrictedUserNumber(from: parameters)
    )
    builder = builder
        .hasUserConsent(privacy.hasUserConsent)
        .doNotSell(privacy.doNotSell)
        .isAgeRestrictedUser(privacy.isAgeRestrictedUser)
    builder = builder.autoClose(bidinfluenceAutoClose(from: serverParameters))
    return builder.build()
}

private func applyUserIdIfNeeded(from parameters: MAAdapterParameters) {
    guard let userId = bidinfluenceUserId(from: parameters.serverParameters) else { return }
    if BidinfluenceSDK.isInitialized() {
        BidinfluenceSDK.setUserId(userId)
    }
}

private func ensureBidinfluenceInitializedIfNeeded(from parameters: MAAdapterParameters) {
    applyBidinfluenceLogging(from: parameters)
    applyUserIdIfNeeded(from: parameters)
    if !BidinfluenceSDK.isInitialized() {
        BidinfluenceSDK.initialize(config: bidinfluenceSDKConfig(from: parameters))
        Logger.maxAdapter("SDK initialized")
    }
    applyPrivacySignals(from: parameters)
}

private func runOnMain(_ block: @escaping () -> Void) {
    if Thread.isMainThread {
        block()
    } else {
        DispatchQueue.main.async(execute: block)
    }
}

/// Holds the ad view reference for async callbacks (Android `adViewHolder[]` parity).
private final class BidinfluenceMAXAdViewHolder {
    var view: UIView?
}

/// Sizes the Bidinfluence view to the MAX ad slot (banner, MREC, leader).
private func applyMAXAdViewSlotConstraints(to view: UIView, size: CGSize) {
    view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
        view.widthAnchor.constraint(equalToConstant: size.width),
        view.heightAnchor.constraint(equalToConstant: size.height)
    ])
}

// MARK: - Adapter

/// AppLovin MAX custom SDK adapter. Class name for MAX dashboard: `ALBidinfluenceMediationAdapter`.
@objc(ALBidinfluenceMediationAdapter)
@available(iOS 13.0, *)
final class ALBidinfluenceMediationAdapter: ALMediationAdapter {

    private static let initLock = NSLock()
    private static var didRunInitialization = false
    private static var lastInitStatus: MAAdapterInitializationStatus = .doesNotApply

    var interstitialPlacementId: String?
    var interstitialReady = false
    var cachedInterstitialPayload: BidinfluenceSDK.BidinfluenceAdPayload?

    var rewardedPlacementId: String?
    var rewardedReady = false
    var cachedRewardedPayload: BidinfluenceSDK.BidinfluenceAdPayload?

    weak var loadedBannerView: UIView?
    private var loadedBannerCallback: AdCallback?

    override var thirdPartySdkName: String { "Bidinfluence" }

    override var adapterVersion: String { "\(Constants.sdkVersion).0" }

    override var sdkVersion: String { Constants.sdkVersion }

    override func initialize(
        with parameters: MAAdapterInitializationParameters,
        completionHandler: @escaping MAAdapterInitializationCompletionHandler
    ) {
        Self.initLock.lock()
        defer { Self.initLock.unlock() }

        if Self.didRunInitialization {
            completionHandler(Self.lastInitStatus, nil)
            return
        }
        Self.didRunInitialization = true

        applyBidinfluenceLogging(from: parameters)
        BidinfluenceSDK.initialize(config: bidinfluenceSDKConfig(from: parameters))
        applyPrivacySignals(from: parameters)
        Logger.maxAdapter("initialize completed")
        Self.lastInitStatus = .initializedSuccess
        completionHandler(.initializedSuccess, nil)
    }

    override func destroy() {
        interstitialPlacementId = nil
        interstitialReady = false
        cachedInterstitialPayload = nil
        rewardedPlacementId = nil
        rewardedReady = false
        cachedRewardedPayload = nil
        loadedBannerView = nil
        loadedBannerCallback = nil
    }

    private func mapLoadError(_ message: String) -> MAAdapterError {
        MAAdapterError(
            adapterError: .unspecified,
            mediatedNetworkErrorCode: MAAdapterError.errorCodeUnspecified,
            mediatedNetworkErrorMessage: message
        )
    }

    private func mapRequestError(_ error: BidinfluenceRequestError) -> MAAdapterError {
        switch error.errorCode {
        case AdErrorCode.noFill:
            return .noFill
        case AdErrorCode.networkError where error.message.localizedCaseInsensitiveContains("timed out"):
            return .timeout
        case AdErrorCode.networkError:
            return .noConnection
        default:
            return MAAdapterError(
                adapterError: .unspecified,
                mediatedNetworkErrorCode: error.errorCode,
                mediatedNetworkErrorMessage: error.message
            )
        }
    }

    fileprivate func loadAndCachePayload(
        placementId: String,
        adType: AdType,
        parameters: MAAdapterParameters,
        completion: @escaping (BidinfluenceSDK.BidinfluenceAdPayload?, MAAdapterError?) -> Void
    ) {
        ensureBidinfluenceInitializedIfNeeded(from: parameters)
        let serverAppId = parameters.serverParameters[BidinfluenceMAXParams.appId] as? String
        logBidinfluenceAdLoad(
            format: adType.rawValue,
            placementId: placementId,
            serverAppId: serverAppId,
            parameters: parameters
        )
        guard BidinfluenceSDK.isInitialized() else {
            completion(nil, .notInitialized)
            return
        }
        guard !placementId.isEmpty else {
            completion(nil, mapLoadError("Missing Bidinfluence placement (MAX Placement ID)."))
            return
        }

        BidinfluenceSDK.loadAdPayload(
            placementId: placementId,
            adType: adType,
            requestTimeoutMs: Constants.maxAdapterAdRequestTimeoutMs
        ) { result in
            switch result {
            case .success(let payload):
                Logger.maxAdapter("load success placementId=\(placementId) adType=\(adType.rawValue)")
                completion(payload, nil)
            case .failure(let error):
                Logger.maxAdapter("load failed placementId=\(placementId) code=\(error.errorCode) message=\(error.message)")
                completion(nil, self.mapRequestError(error))
            }
        }
    }
}

// MARK: - Signal collection

@available(iOS 13.0, *)
extension ALBidinfluenceMediationAdapter: MASignalProvider {

    func collectSignal(with parameters: MASignalCollectionParameters, andNotify delegate: MASignalCollectionDelegate) {
        let signal = BidinfluenceSDK.collectSignal(adapterVersion: adapterVersion)
        delegate.didCollectSignal(signal)
    }
}

// MARK: - Interstitial (video)

@available(iOS 13.0, *)
extension ALBidinfluenceMediationAdapter: MAInterstitialAdapter {

    func loadInterstitialAd(for parameters: MAAdapterResponseParameters, andNotify delegate: MAInterstitialAdapterDelegate) {
        let placement = bidinfluencePlacementId(from: parameters)
        ensureBidinfluenceInitializedIfNeeded(from: parameters)
        interstitialReady = false
        interstitialPlacementId = nil
        cachedInterstitialPayload = nil

        loadAndCachePayload(placementId: placement, adType: .video, parameters: parameters) { [weak self] payload, err in
            runOnMain {
                guard let self else { return }
                if let payload {
                    self.cachedInterstitialPayload = payload
                    self.interstitialPlacementId = placement
                    self.interstitialReady = true
                    delegate.didLoadInterstitialAd()
                } else if let err {
                    delegate.didFailToLoadInterstitialAdWithError(err)
                }
            }
        }
    }

    func showInterstitialAd(for parameters: MAAdapterResponseParameters, andNotify delegate: MAInterstitialAdapterDelegate) {
        let placement = bidinfluencePlacementId(from: parameters)
        guard interstitialReady,
              interstitialPlacementId == placement,
              let payload = cachedInterstitialPayload,
              let presenter = parameters.presentingViewController ?? UIApplication.shared.alsc_topViewController() else {
            let err = MAAdapterError(
                adapterError: MAAdapterError.adDisplayFailedError,
                mediatedNetworkErrorCode: MAAdapterError.adNotReady.code.rawValue,
                mediatedNetworkErrorMessage: MAAdapterError.adNotReady.message
            )
            runOnMain {
                delegate.didFailToDisplayInterstitialAdWithError(err)
            }
            return
        }

        runOnMain {
            BidinfluenceSDK.setDisplayViewController(presenter)
            let callback = BidinfluenceInterstitialMAXCallback(delegate: delegate)
            BidinfluenceSDK.presentCachedAd(payload, from: presenter, callback: callback)
            self.interstitialReady = false
            self.interstitialPlacementId = nil
            self.cachedInterstitialPayload = nil
        }
    }
}

@available(iOS 13.0, *)
private final class BidinfluenceInterstitialMAXCallback: NSObject, AdCallback, BidinfluenceMAXFullscreenLifecycleLogging {
    private weak var delegate: MAInterstitialAdapterDelegate?
    private var didTerminateDisplay = false

    var maxFullscreenAdFormatLabel: String { "interstitial" }

    init(delegate: MAInterstitialAdapterDelegate) {
        self.delegate = delegate
        super.init()
    }

    func onAdLoading(_ placementId: String) {}

    func onAdLoaded(_ placementId: String) {}

    func onAdDisplayed(_ placementId: String) {
        Logger.maxAdapter("interstitial displayed placementId=\(placementId)")
        runOnMain {
            self.delegate?.didDisplayInterstitialAd()
        }
    }

    func onAdClicked(_ placementId: String) {
        runOnMain {
            self.delegate?.didClickInterstitialAd()
        }
    }

    func onAdClosed(_ placementId: String) {
        guard !didTerminateDisplay else { return }
        didTerminateDisplay = true
        Logger.maxAdapter("interstitial hidden placementId=\(placementId)")
        runOnMain {
            self.delegate?.didHideInterstitialAd()
        }
    }

    func onAdFailed(_ placementId: String, errorCode: Int, errorMessage: String) {
        guard !didTerminateDisplay else { return }
        didTerminateDisplay = true
        let err = MAAdapterError(
            adapterError: MAAdapterError.adDisplayFailedError,
            mediatedNetworkErrorCode: errorCode,
            mediatedNetworkErrorMessage: errorMessage
        )
        runOnMain {
            self.delegate?.didFailToDisplayInterstitialAdWithError(err)
        }
    }
}

// MARK: - Rewarded

@available(iOS 13.0, *)
extension ALBidinfluenceMediationAdapter: MARewardedAdapter {

    func loadRewardedAd(for parameters: MAAdapterResponseParameters, andNotify delegate: MARewardedAdapterDelegate) {
        let placement = bidinfluencePlacementId(from: parameters)
        ensureBidinfluenceInitializedIfNeeded(from: parameters)
        rewardedReady = false
        rewardedPlacementId = nil
        cachedRewardedPayload = nil

        loadAndCachePayload(placementId: placement, adType: .video, parameters: parameters) { [weak self] payload, err in
            runOnMain {
                guard let self else { return }
                if let payload {
                    self.cachedRewardedPayload = payload
                    self.rewardedPlacementId = placement
                    self.rewardedReady = true
                    delegate.didLoadRewardedAd()
                } else if let err {
                    delegate.didFailToLoadRewardedAdWithError(err)
                }
            }
        }
    }

    func showRewardedAd(for parameters: MAAdapterResponseParameters, andNotify delegate: MARewardedAdapterDelegate) {
        let placement = bidinfluencePlacementId(from: parameters)
        guard rewardedReady,
              rewardedPlacementId == placement,
              let payload = cachedRewardedPayload,
              let presenter = parameters.presentingViewController ?? UIApplication.shared.alsc_topViewController() else {
            let err = MAAdapterError(
                adapterError: MAAdapterError.adDisplayFailedError,
                mediatedNetworkErrorCode: MAAdapterError.adNotReady.code.rawValue,
                mediatedNetworkErrorMessage: MAAdapterError.adNotReady.message
            )
            runOnMain {
                delegate.didFailToDisplayRewardedAdWithError(err)
            }
            return
        }

        configureReward(for: parameters)
        runOnMain {
            BidinfluenceSDK.setDisplayViewController(presenter)
            let callback = BidinfluenceRewardedMAXCallback(adapter: self, delegate: delegate)
            BidinfluenceSDK.presentCachedAd(payload, from: presenter, callback: callback, isRewarded: true)
            self.rewardedReady = false
            self.rewardedPlacementId = nil
            self.cachedRewardedPayload = nil
        }
    }
}

@available(iOS 13.0, *)
private final class BidinfluenceRewardedMAXCallback: NSObject, AdCallback, BidinfluenceMAXFullscreenLifecycleLogging {
    private weak var adapter: ALBidinfluenceMediationAdapter?
    private weak var delegate: MARewardedAdapterDelegate?
    private var videoCompleted = false
    private var didReward = false
    private var didTerminateDisplay = false

    var maxFullscreenAdFormatLabel: String { "rewarded" }

    init(adapter: ALBidinfluenceMediationAdapter, delegate: MARewardedAdapterDelegate) {
        self.adapter = adapter
        self.delegate = delegate
        super.init()
    }

    func onAdLoading(_ placementId: String) {}

    func onAdLoaded(_ placementId: String) {}

    func onAdDisplayed(_ placementId: String) {
        Logger.maxAdapter("rewarded displayed placementId=\(placementId)")
        runOnMain {
            self.delegate?.didDisplayRewardedAd()
        }
    }

    func onAdClicked(_ placementId: String) {
        runOnMain {
            self.delegate?.didClickRewardedAd()
        }
    }

    func onAdClosed(_ placementId: String) {
        guard !didTerminateDisplay else { return }
        didTerminateDisplay = true
        runOnMain {
            self.maybeReward()
            Logger.maxAdapter("rewarded hidden placementId=\(placementId)")
            self.delegate?.didHideRewardedAd()
        }
    }

    func onAdFailed(_ placementId: String, errorCode: Int, errorMessage: String) {
        guard !didTerminateDisplay else { return }
        didTerminateDisplay = true
        let err = MAAdapterError(
            adapterError: MAAdapterError.adDisplayFailedError,
            mediatedNetworkErrorCode: errorCode,
            mediatedNetworkErrorMessage: errorMessage
        )
        runOnMain {
            self.delegate?.didFailToDisplayRewardedAdWithError(err)
        }
    }

    func onVideoAdCompleted(_ placementId: String) {
        videoCompleted = true
    }

    func onVideoAdSkipped(_ placementId: String) {
        videoCompleted = false
    }

    private func maybeReward() {
        guard !didReward else { return }
        let alwaysReward = adapter?.shouldAlwaysRewardUser == true
        guard RewardedGrantPolicy.shouldGrantReward(
            videoCompleted: videoCompleted,
            alwaysRewardUser: alwaysReward
        ) else { return }
        guard let reward = adapter?.reward else { return }

        didReward = true
        delegate?.didRewardUser(with: reward)
    }
}

// MARK: - Banner / MREC / Leader

@available(iOS 13.0, *)
extension ALBidinfluenceMediationAdapter: MAAdViewAdapter {

    func loadAdViewAd(
        for parameters: MAAdapterResponseParameters,
        adFormat: MAAdFormat,
        andNotify delegate: MAAdViewAdapterDelegate
    ) {
        let placement = bidinfluencePlacementId(from: parameters)

        runOnMain { [weak self] in
            guard let self else { return }
            ensureBidinfluenceInitializedIfNeeded(from: parameters)

            guard BidinfluenceSDK.isInitialized() else {
                Logger.maxAdapter("loadAdViewAd: FAIL not initialized format=\(adFormat.label)")
                delegate.didFailToLoadAdViewAdWithError(.notInitialized)
                return
            }

            guard !placement.isEmpty else {
                Logger.maxAdapter("loadAdViewAd: FAIL missing placement format=\(adFormat.label)")
                delegate.didFailToLoadAdViewAdWithError(self.mapLoadError("Missing Bidinfluence placement (MAX Placement ID)."))
                return
            }

            let serverAppId = parameters.serverParameters[BidinfluenceMAXParams.appId] as? String
            logBidinfluenceAdLoad(
                format: adFormat.label,
                placementId: placement,
                serverAppId: serverAppId,
                parameters: parameters
            )

            if let presenter = parameters.presentingViewController ?? UIApplication.shared.alsc_topViewController() {
                BidinfluenceSDK.setDisplayViewController(presenter)
            }

            // Android parity: all MAX AdView formats use getImageAdView + adViewHolder callback wiring.
            let adViewHolder = BidinfluenceMAXAdViewHolder()
            let callback = BidinfluenceAdViewMAXCallback(delegate: delegate, adViewHolder: adViewHolder)
            self.loadedBannerCallback = callback
            adViewHolder.view = BidinfluenceSDK.getImageAdView(
                placement,
                callback,
                requestTimeoutMs: Constants.maxAdapterAdRequestTimeoutMs
            )
            let view = adViewHolder.view!
            applyMAXAdViewSlotConstraints(to: view, size: adFormat.size)
            self.loadedBannerView = view
        }
    }
}

@available(iOS 13.0, *)
private final class BidinfluenceAdViewMAXCallback: NSObject, AdCallback {
    private weak var delegate: MAAdViewAdapterDelegate?
    private let adViewHolder: BidinfluenceMAXAdViewHolder

    init(delegate: MAAdViewAdapterDelegate, adViewHolder: BidinfluenceMAXAdViewHolder) {
        self.delegate = delegate
        self.adViewHolder = adViewHolder
        super.init()
    }

    func onAdLoading(_ placementId: String) {
        Logger.maxAdapter("adView loading placementId=\(placementId)")
    }

    func onAdLoaded(_ placementId: String) {
        guard let adView = adViewHolder.view else { return }
        Logger.maxAdapter("adView loaded placementId=\(placementId)")
        runOnMain {
            self.delegate?.didLoadAd(forAdView: adView)
        }
    }

    func onAdDisplayed(_ placementId: String) {
        Logger.maxAdapter("adView displayed placementId=\(placementId)")
        runOnMain {
            self.delegate?.didDisplayAdViewAd()
        }
    }

    func onAdClicked(_ placementId: String) {
        runOnMain {
            self.delegate?.didClickAdViewAd()
        }
    }

    func onAdClosed(_ placementId: String) {
        runOnMain {
            self.delegate?.didHideAdViewAd()
        }
    }

    func onAdFailed(_ placementId: String, errorCode: Int, errorMessage: String) {
        Logger.maxAdapter("adView failed placementId=\(placementId) code=\(errorCode) message=\(errorMessage)")
        let err = MAAdapterError(
            adapterError: .unspecified,
            mediatedNetworkErrorCode: errorCode,
            mediatedNetworkErrorMessage: errorMessage
        )
        runOnMain {
            self.delegate?.didFailToLoadAdViewAdWithError(err)
        }
    }
}

// MARK: - UIApplication key window helper

private extension UIApplication {
    func alsc_topViewController() -> UIViewController? {
        let scenes = connectedScenes.compactMap { $0 as? UIWindowScene }
        let keyWindow = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }
        var top = keyWindow?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        if let nav = top as? UINavigationController {
            return nav.visibleViewController
        }
        if let tab = top as? UITabBarController {
            return tab.selectedViewController
        }
        return top
    }
}
