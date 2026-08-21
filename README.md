# tvos_video_player

A Flutter plugin for **hardware-accelerated video playback** on **tvOS / Apple TV**.

Built with `AVFoundation` and `AVKit` (`AVPlayerViewController`), providing smooth, native video playback with full playback control from Dart.

**Owner:** [Shivam Mishra](https://github.com/shivbo96) — mishra.shivam1311@gmail.com

---

## Features

- Hardware-accelerated video decoding via **AVFoundation**
- Native `AVPlayerViewController` rendering (no custom OpenGL required)
- Playback controls: `loadUrl`, `play`, `pause`, `seekTo`, `getPosition`, `getDuration`
- Callbacks: `onReady`, `onPlaybackStateChanged`, `onPositionChanged`, `onError`
- Supports HTTP/HTTPS, HLS, and local file URLs

---

## Requirements

| Requirement | Version |
|---|---|
| Flutter | ≥ 3.3.0 |
| tvOS deployment target | 15.0+ |
| Xcode | 14+ |

---

## Usage

```dart
import 'package:tvos_video_player/tvos_video_player.dart';

TvosVideoPlayerView(
  onViewReady: (controller) async {
    await controller.loadUrl('https://example.com/video.m3u8');
    await controller.play();
  },
)
```

### Controller API

```dart
// Load a video from URL (HTTP, HLS, DASH, local file)
await controller.loadUrl('https://…');

// Playback
await controller.play();
await controller.pause();
await controller.seekTo(Duration(seconds: 30));

// Query
final position = await controller.getPosition(); // seconds as double
final duration = await controller.getDuration(); // seconds as double

// State callbacks (ValueNotifier)
controller.isReadyNotifier.addListener(() { … });
controller.isPlayingNotifier.addListener(() { … });
controller.positionNotifier.addListener(() { … });
controller.durationNotifier.addListener(() { … });
controller.errorNotifier.addListener(() { … });
```

---

## Setup

### 1. Add to `pubspec.yaml`

```yaml
dependencies:
  tvos_video_player:
    path: ../plugins/tvos_video_player
```

### 2. Build

```bash
flutter run
```

> The plugin is registered automatically via the Flutter plugin registry. No manual Podfile changes are needed.

---

## License

MIT License — Copyright © 2026 [Shivam Mishra](https://github.com/shivbo96)
