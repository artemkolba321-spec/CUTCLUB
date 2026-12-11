import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../models/timeline_clip.dart';

class VideoPreview extends StatefulWidget {
  const VideoPreview({super.key, required this.clip});

  final TimelineClip? clip;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  late final Player player = Player();
  late final VideoController controller = VideoController(player);

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<String>? _errorSubscription;

  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  String? loadedPath;
  String? error;
  bool loading = false;
  int _loadRequest = 0;

  @override
  void initState() {
    super.initState();
    _positionSubscription = player.stream.position.listen((value) {
      if (mounted) setState(() => position = value);
    });
    _durationSubscription = player.stream.duration.listen((value) {
      if (mounted) setState(() => duration = value);
    });
    _errorSubscription = player.stream.error.listen((value) {
      if (mounted) setState(() => error = value);
    });
    _loadClip(widget.clip);
  }

  @override
  void didUpdateWidget(covariant VideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clip?.mediaPath != widget.clip?.mediaPath ||
        oldWidget.clip?.isAudio != widget.clip?.isAudio) {
      _loadClip(widget.clip);
    }
  }

  Future<void> _loadClip(TimelineClip? clip) async {
    final request = ++_loadRequest;
    final mediaPath = clip?.mediaPath;

    if (clip == null || clip.isAudio || mediaPath == null) {
      loadedPath = null;
      if (mounted) {
        setState(() {
          loading = false;
          error = null;
          position = Duration.zero;
          duration = Duration.zero;
        });
      }
      await player.stop();
      return;
    }

    if (loadedPath == mediaPath && player.state.duration > Duration.zero) {
      return;
    }

    loadedPath = mediaPath;
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
        position = Duration.zero;
        duration = Duration.zero;
      });
    }

    try {
      // Start playback as soon as a video is selected. This also makes the
      // preview useful immediately after dropping a clip on the timeline.
      await player.open(Media(mediaPath), play: true);
      if (request == _loadRequest && mounted) {
        await player.play();
      }
    } catch (exception) {
      if (request == _loadRequest && mounted) {
        setState(() => error = exception.toString());
      }
    } finally {
      if (request == _loadRequest && mounted) {
        setState(() => loading = false);
      }
    }
  }

  ColorFilter? _filter(TimelineClip? clip) {
    if (clip == null || clip.effect == 'none' || clip.isAudio) return null;

    final amount = clip.intensity.clamp(0.0, 1.0);
    if (clip.effect == 'mono') {
      const identity = <double>[
        1, 0, 0, 0, 0,
        0, 1, 0, 0, 0,
        0, 0, 1, 0, 0,
        0, 0, 0, 1, 0,
      ];
      const grayscale = <double>[
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0, 0, 0, 1, 0,
      ];
      return ColorFilter.matrix(
        List.generate(
          20,
          (index) => identity[index] * (1 - amount) +
              grayscale[index] * amount,
        ),
      );
    }

    final tint = switch (clip.effect) {
      'warm' => const Color(0xFFFF9B52),
      'cool' => const Color(0xFF62A9FF),
      'vivid' => const Color(0xFFB45DFF),
      _ => Colors.transparent,
    };
    return ColorFilter.mode(
      tint.withOpacity(amount * 0.28),
      BlendMode.softLight,
    );
  }

  String _formatTime(Duration value) {
    final minutes = value.inMinutes.toString().padLeft(2, '0');
    final seconds = (value.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _loadRequest++;
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _errorSubscription?.cancel();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clip = widget.clip;
    final isAudio = clip?.isAudio ?? false;
    final sliderMax = duration.inMilliseconds > 0
        ? duration.inMilliseconds.toDouble()
        : 1.0;
    final sliderValue = position.inMilliseconds
        .clamp(0, duration.inMilliseconds > 0 ? duration.inMilliseconds : 0)
        .toDouble();

    return Container(
      color: const Color(0xFF08080C),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: clip == null
                  ? const Text(
                      'Select a video clip to preview',
                      style: TextStyle(color: Colors.grey),
                    )
                  : isAudio
                      ? const Text(
                          'Audio clip selected',
                          style: TextStyle(color: Colors.grey),
                        )
                      : loading
                          ? const CircularProgressIndicator()
                          : error != null
                              ? Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    'Could not play this video:\\n$error',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.orange,
                                    ),
                                  ),
                                )
                              : AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: ColorFiltered(
                                    colorFilter: _filter(clip) ??
                                        const ColorFilter.mode(
                                          Colors.transparent,
                                          BlendMode.dst,
                                        ),
                                    child: Video(controller: controller),
                                  ),
                                ),
            ),
          ),
          SizedBox(
            height: 48,
            child: Row(
              children: [
                IconButton(
                  onPressed: clip == null || isAudio || loading
                      ? null
                      : () => player.playOrPause(),
                  icon: StreamBuilder<bool>(
                    stream: player.stream.playing,
                    initialData: player.state.playing,
                    builder: (context, snapshot) => Icon(
                      snapshot.data == true
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),
                  ),
                ),
                Text(
                  _formatTime(position),
                  style: const TextStyle(fontSize: 10),
                ),
                Expanded(
                  child: Slider(
                    value: sliderValue.clamp(0.0, sliderMax),
                    max: sliderMax,
                    onChanged: clip == null || isAudio || duration == Duration.zero
                        ? null
                        : (value) => player.seek(
                              Duration(milliseconds: value.round()),
                            ),
                  ),
                ),
                Text(
                  _formatTime(duration),
                  style: const TextStyle(fontSize: 10),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
