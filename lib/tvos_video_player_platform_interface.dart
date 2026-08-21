import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'tvos_video_player_method_channel.dart';

abstract class TvosVideoPlayerPlatform extends PlatformInterface {
  /// Constructs a TvosVideoPlayerPlatform.
  TvosVideoPlayerPlatform() : super(token: _token);

  static final Object _token = Object();

  static TvosVideoPlayerPlatform _instance = MethodChannelTvosVideoPlayer();

  /// The default instance of [TvosVideoPlayerPlatform] to use.
  ///
  /// Defaults to [MethodChannelTvosVideoPlayer].
  static TvosVideoPlayerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [TvosVideoPlayerPlatform] when
  /// they register themselves.
  static set instance(TvosVideoPlayerPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
