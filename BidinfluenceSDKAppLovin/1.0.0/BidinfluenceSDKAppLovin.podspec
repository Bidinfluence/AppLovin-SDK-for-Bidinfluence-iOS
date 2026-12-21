Pod::Spec.new do |spec|
  spec.name         = "BidinfluenceSDKAppLovin"
  spec.version      = "1.0.0"
  spec.summary      = "Bidinfluence iOS SDK with embedded AppLovin MAX adapter (single dependency for mediation)"
  spec.description  = <<-DESC
                      All Bidinfluence runtime sources plus the AppLovin MAX mediation adapter in one pod.
                      Add this pod for AppLovin MAX — no separate BidinfluenceSDK pod is required.

                      Recommended for iOS 15+. Video ads use Google IMA.
                      For iOS 14 support, use BidinfluenceSDKAppLovinLegacy instead.

                      Adapter class for MAX dashboard: ALBidinfluenceMediationAdapter

                      Supported formats: Banner, MREC, Interstitial (video), Rewarded
                      Native MAX is not supported in this release.

                      Install only one of BidinfluenceSDKAppLovin or BidinfluenceSDKAppLovinLegacy per target.
                      DESC

  spec.homepage     = "https://bidinfluence.com"
  spec.license      = { :type => "MIT", :file => "LICENSE" }
  spec.author       = { "Bidinfluence" => "generalisimys20132@gmail.com" }

  spec.platform     = :ios, "15.0"
  spec.ios.deployment_target = "15.0"
  spec.swift_versions = ["5.9"]

  spec.documentation_url = "https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS"

  spec.source       = {
    :git => "https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS.git",
    :tag => "v#{spec.version}"
  }

  spec.module_name = "BidinfluenceSDK"

  spec.source_files = "bidinfluenceSdk/**/*.{swift,h,m}"
  spec.public_header_files = "bidinfluenceSdk/bidinfluenceSdk.h"
  spec.exclude_files = [
    "bidinfluenceSdk/Tests/**/*",
    "bidinfluenceSdk/Controller/**/*",
    "bidinfluenceSdk/Views/SDKTestView.swift",
    "bidinfluenceSdk/Views/ContentView.swift",
    "bidinfluenceSdk/Views/CustomAdRenderView.swift",
    "bidinfluenceSdk/Views/IMAVideoAdHandler.swift.disabled",
    "bidinfluenceSdk/Logger/SDKLogger.swift"
  ]

  spec.dependency "GoogleAds-IMA-iOS-SDK", "~> 3.32.0"
  spec.dependency "AppLovinSDK", "~> 13.2"

  spec.frameworks = "UIKit", "WebKit", "AVFoundation", "MediaPlayer"

  spec.requires_arc = true

  spec.pod_target_xcconfig = {
    "SWIFT_STRICT_CONCURRENCY" => "off"
  }

  spec.user_target_xcconfig = {
    "SWIFT_STRICT_CONCURRENCY" => "off"
  }
end
