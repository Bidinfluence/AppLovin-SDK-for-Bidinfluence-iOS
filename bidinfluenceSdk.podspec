Pod::Spec.new do |spec|
  spec.name         = "BidinfluenceSDK"
  spec.version      = "1.0.0"
  spec.summary      = "[Deprecated] Use BidinfluenceSDKAppLovin or BidinfluenceSDKAppLovinLegacy"
  spec.description  = <<-DESC
                      DEPRECATED: This pod excludes the AppLovin MAX adapter.
                      For mediation, use pod 'BidinfluenceSDKAppLovin' (iOS 15+) or
                      pod 'BidinfluenceSDKAppLovinLegacy' (iOS 14+).
                      This pod is no longer published in new integrations.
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

  spec.source_files = "bidinfluenceSdk/**/*.{swift,h,m}"
  spec.exclude_files = [
    "bidinfluenceSdk/AppLovin/**/*",
    "bidinfluenceSdk/Tests/**/*",
    "bidinfluenceSdk/Controller/**/*",
    "bidinfluenceSdk/Views/SDKTestView.swift",
    "bidinfluenceSdk/Views/ContentView.swift",
    "bidinfluenceSdk/Views/CustomAdRenderView.swift",
    "bidinfluenceSdk/Views/IMAVideoAdHandler.swift.disabled",
    "bidinfluenceSdk/Logger/SDKLogger.swift",
    "bidinfluenceSdk/Video/Legacy/**/*"
  ]
  spec.public_header_files = "bidinfluenceSdk/bidinfluenceSdk.h"

  spec.dependency "GoogleAds-IMA-iOS-SDK", "~> 3.32.0"

  spec.frameworks = "UIKit", "WebKit", "AVFoundation", "MediaPlayer"

  spec.requires_arc = true

  spec.pod_target_xcconfig = {
    "SWIFT_STRICT_CONCURRENCY" => "off"
  }

  spec.user_target_xcconfig = {
    "SWIFT_STRICT_CONCURRENCY" => "off"
  }
end
