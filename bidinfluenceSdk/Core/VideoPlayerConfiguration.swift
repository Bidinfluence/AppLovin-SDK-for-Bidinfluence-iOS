import UIKit

public enum BidinfluenceVideoPlayerType: String {
    case ima
    case custom
}

public protocol BidinfluenceCustomVideoPlayer: AnyObject {
    func setPlacementInfo(_ placementId: String, callback: AdCallback?)
    func setParentViewController(_ viewController: UIViewController?)
    func loadVAST(source: String, isURL: Bool, clickURL: String?)
    func cleanup()
}

public protocol BidinfluenceCustomVideoPlayerFactory: AnyObject {
    func makeVideoPlayer() -> (UIView & BidinfluenceCustomVideoPlayer)
}
