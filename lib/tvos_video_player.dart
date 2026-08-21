import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum PlaybackStatus {
  playing,
  paused,
  stopped,
}

enum VideoSourceType {
  network,
  file,
}

class VideoSource {
  final String path;
  final VideoSourceType type;
  final Map<String, String>? headers;

  VideoSource({
    required this.path,
    required this.type,
    this.headers,
  });

  static Future<VideoSource> init({
    required String path,
    required VideoSourceType type,
    Map<String, String>? headers,
  }) async {
    return VideoSource(path: path, type: type, headers: headers);
  }
}

class PlaybackInfo {
  final PlaybackStatus status;
  final int position;
  PlaybackInfo({required this.status, required this.position});
}

class VideoInfo {
  final int duration;
  VideoInfo({required this.duration});
}

class PlayerEventNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class NativeVideoPlayerController {
  final int viewId;
  late final MethodChannel _channel;
  
  PlaybackInfo? playbackInfo = PlaybackInfo(status: PlaybackStatus.stopped, position: 0);
  VideoInfo? videoInfo = VideoInfo(duration: 0);
  
  final PlayerEventNotifier onPlaybackReady = PlayerEventNotifier();
  final PlayerEventNotifier onPlaybackStatusChanged = PlayerEventNotifier();
  final PlayerEventNotifier onPlaybackPositionChanged = PlayerEventNotifier();
  final PlayerEventNotifier onPlaybackEnded = PlayerEventNotifier();
  final PlayerEventNotifier onError = PlayerEventNotifier();

  NativeVideoPlayerController(this.viewId) {
    _channel = MethodChannel('tvos_video_player_view_$viewId');
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onReady':
        final duration = await _channel.invokeMethod<double>('getDuration');
        videoInfo = VideoInfo(duration: duration?.toInt() ?? 0);
        onPlaybackReady.notify();
        break;
      case 'onPlaybackStateChanged':
        final isPlaying = call.arguments['isPlaying'] as bool;
        playbackInfo = PlaybackInfo(status: isPlaying ? PlaybackStatus.playing : PlaybackStatus.paused, position: playbackInfo?.position ?? 0);
        onPlaybackStatusChanged.notify();
        break;
      case 'onPositionChanged':
        final double posDelay = call.arguments['position'] ?? 0.0;
        final double dur = call.arguments['duration'] ?? 0.0;
        playbackInfo = PlaybackInfo(status: playbackInfo?.status ?? PlaybackStatus.paused, position: posDelay.toInt());
        videoInfo = VideoInfo(duration: dur.toInt());
        onPlaybackPositionChanged.notify();
        
        if (dur > 0 && posDelay >= dur) {
           onPlaybackEnded.notify();
        }
        break;
      case 'onError':
        onError.notify();
        break;
    }
  }

  Future<void> loadVideoSource(VideoSource source) async {
    final args = <String, dynamic>{'url': source.path};
    final headers = source.headers;
    if (headers != null && headers.isNotEmpty) {
      args['headers'] = headers;
    }
    await _channel.invokeMethod('loadUrl', args);
  }

  Future<void> play() async {
    await _channel.invokeMethod('play');
  }

  Future<void> pause() async {
    await _channel.invokeMethod('pause');
  }

  Future<void> seekTo(int seconds) async {
    await _channel.invokeMethod('seekTo', {'timeInSeconds': seconds.toDouble()});
  }
}

class NativeVideoPlayerView extends StatelessWidget {
  final Function(NativeVideoPlayerController) onViewReady;

  const NativeVideoPlayerView({
    super.key,
    required this.onViewReady,
  });


  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: UiKitView(
        viewType: 'tvos_video_player_view',
        onPlatformViewCreated: (id) {
          debugPrint("tvos_video_player_view: onPlatformViewCreated fired with id $id");
          onViewReady(NativeVideoPlayerController(id));
        },
        creationParamsCodec: const StandardMessageCodec(),
      ),
    );
  }
}
