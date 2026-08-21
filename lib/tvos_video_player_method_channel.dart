import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'tvos_video_player_platform_interface.dart';

/// An implementation of [TvosVideoPlayerPlatform] that uses method channels.
class MethodChannelTvosVideoPlayer extends TvosVideoPlayerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('tvos_video_player');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
