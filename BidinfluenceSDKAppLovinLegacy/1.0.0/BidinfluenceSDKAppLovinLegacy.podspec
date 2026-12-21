Pod::Spec.new do |spec|
  spec.name         = "BidinfluenceSDKAppLovinLegacy"
  spec.version      = "1.0.0"
  spec.summary      = "Bidinfluence iOS SDK with AppLovin MAX adapter for iOS 14+ (AVPlayer VAST, no Google IMA)"
  spec.description  = <<-DESC
                      Legacy integration path for apps that must support iOS 14.
                      Same module name (BidinfluenceSDK) and MAX adapter (ALBidinfluenceMediationAdapter) as the modern pod.
                      Video ads use an AVPlayer-based VAST player instead of Google IMA.

                      Install only one of BidinfluenceSDKAppLovin or BidinfluenceSDKAppLovinLegacy per target.
                      DESC

  spec.homepage     = "https://bidinfluence.com"
  spec.license      = { :type => "MIT", :file => "LICENSE" }
  spec.author       = { "Bidinfluence" => "generalisimys20132@gmail.com" }

  spec.platform     = :ios, "14.0"
  spec.ios.deployment_target = "14.0"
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
    "bidinfluenceSdk/Views/IMAVideoAdHandler.swift",
    "bidinfluenceSdk/Views/IMAVideoAdHandler.swift.disabled",
    "bidinfluenceSdk/Views/IMAViewController.swift",
    "bidinfluenceSdk/Logger/SDKLogger.swift"
  ]

  spec.dependency "AppLovinSDK", "~> 13.2"

  spec.frameworks = "UIKit", "WebKit", "AVFoundation", "MediaPlayer"

  spec.requires_arc = true

  spec.pod_target_xcconfig = {
    "SWIFT_ACTIVE_COMPILATION_CONDITIONS" => "$(inherited) BIDINFLUENCE_LEGACY_VIDEO",
    "SWIFT_STRICT_CONCURRENCY" => "off"
  }

  spec.user_target_xcconfig = {
    "SWIFT_STRICT_CONCURRENCY" => "off"
  }
end
