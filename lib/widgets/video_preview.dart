import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../app.dart';
import '../models/timeline_clip.dart';
import '../services/media_tools.dart';

class VideoPreview extends StatefulWidget {
  const VideoPreview({super.key, required this.clip, this.onPositionChanged});

  final TimelineClip? clip;
  final ValueChanged<Duration>? onPositionChanged;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  late final Player player = Player();
  late final VideoController controller = VideoController(player);

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<String>? _errorSubscription;
  StreamSubscription<bool>? _playingSubscription;
  Timer? _frameTimer;

  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  String? loadedPath;
  String? _loadedClipId;
  String? error;
  Uint8List? frameBytes;
  bool loading = false;
  bool _capturingFrame = false;
  File? _imagePreviewFile;
  int _loadRequest = 0;

  @override
  void initState() {
    super.initState();
    _positionSubscription = player.stream.position.listen((value) {
      if (mounted) {
        setState(() => position = value);
        widget.onPositionChanged?.call(value);
      }
    });
    _durationSubscription = player.stream.duration.listen((value) {
      if (mounted) setState(() => duration = value);
    });
    _errorSubscription = player.stream.error.listen((value) {
      if (!mounted) return;
      setState(() {
        error = value;
        loading = false;
      });
    });
    _playingSubscription = player.stream.playing.listen((playing) {
      if (!Platform.isLinux || loadedPath == null) return;
      if (playing) {
        _startFrameCapture();
      } else {
        _frameTimer?.cancel();
        _frameTimer = null;
        _captureFrame();
      }
    });
    _loadClip(widget.clip);
  }

  @override
  void didUpdateWidget(covariant VideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clip?.id != widget.clip?.id ||
        oldWidget.clip?.mediaPath != widget.clip?.mediaPath ||
        oldWidget.clip?.isAudio != widget.clip?.isAudio ||
        oldWidget.clip?.isImage != widget.clip?.isImage ||
        oldWidget.clip?.duration != widget.clip?.duration) {
      _loadClip(widget.clip);
    }
  }

  Future<void> _captureFrame() async {
    if (!Platform.isLinux ||
        _capturingFrame ||
        loadedPath == null ||
        widget.clip?.isAudio == true ||
        widget.clip?.isImage == true) {
      return;
    }
    _capturingFrame = true;
    try {
      final bytes = await player.screenshot(format: 'image/jpeg');
      if (bytes != null && bytes.isNotEmpty && mounted) {
        setState(() => frameBytes = bytes);
      }
    } catch (_) {
      // Keep native Video texture as a fallback if screenshot is unavailable.
    } finally {
      _capturingFrame = false;
    }
  }

  void _startFrameCapture() {
    _frameTimer?.cancel();
    if (!Platform.isLinux) return;
    // The compatibility renderer uses decoded mpv screenshots rather than
    // Flutter's external GL texture, which may be black on some Linux stacks.
    if (player.state.playing) {
      _frameTimer = Timer.periodic(
        const Duration(milliseconds: 300),
        (_) => _captureFrame(),
      );
    }
    // Let mpv decode before requesting the initial screenshot.
    Future<void>.delayed(const Duration(milliseconds: 350), _captureFrame);
  }

  Future<void> _loadClip(TimelineClip? clip) async {
    final request = ++_loadRequest;
    final mediaPath = clip?.mediaPath;
    _frameTimer?.cancel();
    _frameTimer = null;

    if (clip == null || clip.isAudio || mediaPath == null) {
      loadedPath = null;
      _loadedClipId = null;
      if (mounted) {
        setState(() {
          loading = false;
          error = null;
          frameBytes = null;
          position = Duration.zero;
          duration = Duration.zero;
        });
      }
      await player.stop();
      return;
    }

    if (clip.isImage) {
      loadedPath = mediaPath;
      _loadedClipId = clip.id;
      if (mounted) {
        setState(() {
          loading = true;
          error = null;
          frameBytes = null;
          _imagePreviewFile = null;
          position = Duration.zero;
          duration = Duration.zero;
        });
      }
      await player.stop();
      final imageFile = await MediaTools.previewImageFile(mediaPath);
      if (request == _loadRequest && mounted) {
        setState(() {
          _imagePreviewFile = imageFile;
          loading = false;
          if (imageFile == null) {
            error = 'Не удалось прочитать изображение. Проверь файл и формат.';
          }
        });
      }
      return;
    }

    if (_loadedClipId == clip.id && loadedPath == mediaPath &&
        player.state.duration > Duration.zero) {
      _startFrameCapture();
      return;
    }

    loadedPath = mediaPath;
    _loadedClipId = clip.id;
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
        frameBytes = null;
        position = Duration.zero;
        duration = Duration.zero;
      });
    }

    try {
      await player.stop();
      await player.setVolume(100);
      await player.open(Media(mediaPath), play: true);
      if (request == _loadRequest && mounted) {
        await player.play();
        _startFrameCapture();
      }
    } catch (exception) {
      if (request == _loadRequest && mounted) {
        setState(() {
          error = exception.toString();
          loading = false;
        });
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
      tint.withValues(alpha: amount * 0.28),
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
    _frameTimer?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _errorSubscription?.cancel();
    _playingSubscription?.cancel();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clip = widget.clip;
    final isAudio = clip?.isAudio ?? false;
    final isImage = clip?.isImage ?? false;
    final maxMilliseconds =
        duration.inMilliseconds > 0 ? duration.inMilliseconds : 1;
    final sliderValue =
        position.inMilliseconds.clamp(0, maxMilliseconds).toDouble();
    final videoFilter = _filter(clip);

    Widget viewer;
    if (clip == null) {
      viewer = const _PreviewMessage(
        icon: Icons.movie_creation_outlined,
        title: 'READY TO EDIT',
        subtitle: 'Выбери клип в Media Pool или на таймлайне.',
      );
    } else if (isAudio) {
      viewer = const _PreviewMessage(
        icon: Icons.graphic_eq,
        title: 'AUDIO CLIP',
        subtitle: 'Аудиофайл находится на дорожке AUDIO.',
      );
    } else if (isImage && loading) {
      viewer = const CircularProgressIndicator(color: CutClubColors.violet);
    } else if (isImage && error != null) {
      viewer = _PreviewMessage(
        icon: Icons.broken_image_outlined,
        title: 'IMAGE ERROR',
        subtitle: error!,
        color: CutClubColors.danger,
      );
    } else if (isImage) {
      final image = Image.file(
        _imagePreviewFile ?? File(clip.mediaPath),
        fit: BoxFit.contain,
        errorBuilder: (_, imageError, _) => _PreviewMessage(
          icon: Icons.broken_image_outlined,
          title: 'IMAGE ERROR',
          subtitle: imageError.toString(),
          color: CutClubColors.danger,
        ),
      );
      viewer = videoFilter == null
          ? image
          : ColorFiltered(colorFilter: videoFilter, child: image);
    } else if (loading) {
      viewer = const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: CutClubColors.violet),
          SizedBox(height: 14),
          Text('Загружаю видео…',
              style: TextStyle(color: CutClubColors.textMuted, fontSize: 11)),
        ],
      );
    } else if (error != null) {
      viewer = _PreviewMessage(
        icon: Icons.warning_amber_rounded,
        title: 'PREVIEW ERROR',
        subtitle: error!,
        color: CutClubColors.danger,
      );
    } else if (Platform.isLinux && frameBytes == null && !loading) {
      viewer = const CircularProgressIndicator(
        color: CutClubColors.violet,
      );
    } else if (frameBytes != null) {
      final image = Image.memory(
        frameBytes!,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, imageError, _) => _PreviewMessage(
          icon: Icons.broken_image_outlined,
          title: 'FRAME ERROR',
          subtitle: imageError.toString(),
          color: CutClubColors.danger,
        ),
      );
      viewer = videoFilter == null
          ? image
          : ColorFiltered(colorFilter: videoFilter, child: image);
    } else if (!Platform.isLinux) {
      final video = Video(controller: controller);
      viewer = AspectRatio(
        aspectRatio: 16 / 9,
        child: videoFilter == null
            ? video
            : ColorFiltered(colorFilter: videoFilter, child: video),
      );
    } else {
      viewer = const CircularProgressIndicator(
        color: CutClubColors.violet,
      );
    }

    return Container(
      color: const Color(0xFF080A0F),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: const Color(0xFF050609),
                    alignment: Alignment.center,
                    child: viewer,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 54,
            decoration: const BoxDecoration(
              color: CutClubColors.panel,
              border: Border(top: BorderSide(color: CutClubColors.border)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                IconButton(
                  tooltip: 'Play / Pause',
                  onPressed: clip == null || isAudio || isImage || loading
                      ? null
                      : () => player.playOrPause(),
                  icon: StreamBuilder<bool>(
                    stream: player.stream.playing,
                    initialData: player.state.playing,
                    builder: (context, snapshot) => Icon(
                      snapshot.data == true
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: CutClubColors.mint,
                      size: 26,
                    ),
                  ),
                ),
                Text(_formatTime(position),
                    style: const TextStyle(
                      fontSize: 10,
                      color: CutClubColors.textMuted,
                    )),
                Expanded(
                  child: Slider(
                    value: sliderValue,
                    max: maxMilliseconds.toDouble(),
                    onChanged: clip == null ||
                            isAudio ||
                            isImage ||
                            duration == Duration.zero
                        ? null
                        : (value) => player.seek(
                              Duration(milliseconds: value.round()),
                            ),
                  ),
                ),
                if (Platform.isLinux && !isImage && !isAudio && clip != null)
                  const Tooltip(
                    message: 'Linux compatibility renderer: periodic decoded frames',
                    child: Icon(Icons.memory_outlined,
                        size: 13, color: CutClubColors.mint),
                  ),
                const SizedBox(width: 8),
                Text(
                  isImage ? 'STILL' : _formatTime(duration),
                  style: const TextStyle(
                    fontSize: 10,
                    color: CutClubColors.textMuted,
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewMessage extends StatelessWidget {
  const _PreviewMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color = CutClubColors.textMuted,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 38, color: color),
          const SizedBox(height: 14),
          Text(title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                fontSize: 10,
              )),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: CutClubColors.textMuted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
