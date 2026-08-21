import Flutter
import UIKit
import AVKit
import AVFoundation

class TvosVideoPlayerView: NSObject, FlutterPlatformView {
    private let _view: UIView
    private let playerViewController: AVPlayerViewController
    private let methodChannel: FlutterMethodChannel
    private var player: AVPlayer?
    private var timeObserverToken: Any?
    private var statusObserver: NSKeyValueObservation?
    private var rateObserver: NSKeyValueObservation?

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger
    ) {
        _view = UIView(frame: frame)
        playerViewController = AVPlayerViewController()
        playerViewController.showsPlaybackControls = false
        playerViewController.view.frame = _view.bounds
        playerViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        _view.addSubview(playerViewController.view)

        methodChannel = FlutterMethodChannel(name: "tvos_video_player_view_\(viewId)", binaryMessenger: messenger)
        
        super.init()
        
        methodChannel.setMethodCallHandler({ [weak self] (call, result) in
            self?.handle(call, result: result)
        })
    }

    func view() -> UIView {
        return _view
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "loadUrl":
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
                try AVAudioSession.sharedInstance().setActive(true)
            } catch {
                print("Failed to set AVAudioSession category: \(error)")
            }
            if let args = call.arguments as? [String: Any], let urlString = args["url"] as? String, let url = URL(string: urlString) {
                var httpHeaders: [String: String] = [:]
                if let rawHeaders = args["headers"] as? [String: Any] {
                    for (key, value) in rawHeaders {
                        if let stringValue = value as? String, !stringValue.isEmpty {
                            httpHeaders[key] = stringValue
                        }
                    }
                }

                let asset: AVURLAsset
                if httpHeaders.isEmpty {
                    asset = AVURLAsset(url: url)
                } else {
                    asset = AVURLAsset(url: url, options: [
                        "AVURLAssetHTTPHeaderFieldsKey": httpHeaders
                    ])
                }
                let item = AVPlayerItem(asset: asset)
                let newPlayer = AVPlayer(playerItem: item)
                playerViewController.player = newPlayer
                setupPlayerObservers(player: newPlayer)
                self.player = newPlayer
                result(nil)
            } else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing or invalid url", details: nil))
            }
        case "play":
            player?.play()
            result(nil)
        case "pause":
            player?.pause()
            result(nil)
        case "seekTo":
            if let args = call.arguments as? [String: Any], let timeInSeconds = args["timeInSeconds"] as? Double {
                let time = CMTime(seconds: timeInSeconds, preferredTimescale: 1000)
                player?.seek(to: time, completionHandler: { success in
                    result(success)
                })
            } else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing timeInSeconds", details: nil))
            }
        case "getPosition":
            let position = player?.currentTime().seconds ?? 0
            result(position)
        case "getDuration":
            let duration = player?.currentItem?.duration.seconds ?? 0
            if duration.isNaN {
                result(0)
            } else {
                result(duration)
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func setupPlayerObservers(player: AVPlayer) {
        if let token = timeObserverToken {
            self.player?.removeTimeObserver(token)
            timeObserverToken = nil
        }
        
        statusObserver?.invalidate()
        rateObserver?.invalidate()
        
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            let duration = player.currentItem?.duration.seconds ?? 0
            let seconds = time.seconds
            self.methodChannel.invokeMethod("onPositionChanged", arguments: ["position": seconds, "duration": duration.isNaN ? 0 : duration])
        }
        
        statusObserver = player.currentItem?.observe(\.status, options: [.new, .old]) { [weak self] item, change in
            guard let self = self else { return }
            if item.status == .readyToPlay {
                self.methodChannel.invokeMethod("onReady", arguments: nil)
            } else if item.status == .failed {
                let errorMsg = item.error?.localizedDescription ?? "Unknown AVPlayerItem error"
                print("AVPlayerItem failed: \(errorMsg)")
                self.methodChannel.invokeMethod("onError", arguments: ["error": errorMsg])
            }
        }
        
        rateObserver = player.observe(\.rate, options: [.new, .old]) { [weak self] player, change in
            guard let self = self else { return }
            self.methodChannel.invokeMethod("onPlaybackStateChanged", arguments: ["isPlaying": player.rate > 0])
        }
    }
}
