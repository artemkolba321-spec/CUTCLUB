import 'dart:io';

import '../models/timeline_clip.dart';

class ExportResult {
  const ExportResult({required this.outputPath, required this.message});

  final String outputPath;
  final String message;
}

class MediaTools {
  static final Map<String, Future<File?>> _visualCache = {};

  static Future<File?> thumbnailFile(String path) {
    return _visualCache.putIfAbsent('thumb:$path', () async {
      try {
        final source = File(path);
        if (!await source.exists()) return null;
        if (TimelineClip.isImagePath(path)) return source;

        final target = File(
          '${Directory.systemTemp.path}/cutclub_${path.hashCode}_thumb.jpg',
        );
        if (await target.exists()) return target;
        final result = await Process.run('ffmpeg', [
          '-y', '-ss', '0.2', '-i', path, '-frames:v', '1',
          '-vf', 'scale=240:-1', '-q:v', '5', target.path,
        ]);
        return result.exitCode == 0 && await target.exists() ? target : null;
      } catch (_) {
        return null;
      }
    });
  }

  static Future<File?> waveformFile(String path) {
    return _visualCache.putIfAbsent('wave:$path', () async {
      try {
        final target = File(
          '${Directory.systemTemp.path}/cutclub_${path.hashCode}_wave.png',
        );
        if (await target.exists()) return target;
        final result = await Process.run('ffmpeg', [
          '-y', '-i', path, '-filter_complex',
          'showwavespic=s=600x90:colors=0x65D6C5',
          '-frames:v', '1', target.path,
        ]);
        return result.exitCode == 0 && await target.exists() ? target : null;
      } catch (_) {
        return null;
      }
    });
  }

  static Future<Duration?> probeDuration(String path) async {
    if (TimelineClip.isImagePath(path)) return null;
    try {
      final result = await Process.run('ffprobe', [
        '-v', 'error', '-show_entries', 'format=duration',
        '-of', 'default=noprint_wrappers=1:nokey=1', path,
      ]);
      if (result.exitCode != 0) return null;
      final seconds = double.tryParse('${result.stdout}'.trim());
      if (seconds == null || !seconds.isFinite || seconds <= 0) return null;
      return Duration(milliseconds: (seconds * 1000).round());
    } catch (_) {
      return null;
    }
  }

  static Future<bool> hasAudio(String path) async {
    if (TimelineClip.isImagePath(path) || TimelineClip.isAudioPath(path)) {
      return TimelineClip.isAudioPath(path);
    }
    try {
      final result = await Process.run('ffprobe', [
        '-v', 'error', '-select_streams', 'a:0',
        '-show_entries', 'stream=codec_type', '-of', 'csv=p=0', path,
      ]);
      return result.exitCode == 0 && '${result.stdout}'.trim().isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<ExportResult> exportProject({
    required List<TimelineClip> clips,
    required String outputPath,
    required void Function(String) onProgress,
    bool previewMode = false,
  }) async {
    final videos = clips.where((clip) => !clip.isAudio).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final audios = clips.where((clip) => clip.isAudio).toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    if (videos.isEmpty) {
      throw Exception('Добавьте хотя бы один клип на дорожку VIDEO.');
    }

    final missing = clips.where((clip) => !File(clip.mediaPath).existsSync());
    if (missing.isNotEmpty) {
      throw Exception('Файл не найден: ${missing.first.mediaPath}');
    }

    final args = <String>['-y'];
    final allClips = [...videos, ...audios];
    for (final clip in allClips) {
      if (clip.isImage) {
        // Turn a still image into a finite 30 fps input matching its clip length.
        args.addAll([
          '-loop', '1',
          '-framerate', '30',
          '-t', clip.duration.toStringAsFixed(3),
        ]);
      }
      args.addAll(['-i', clip.mediaPath]);
    }

    final filters = <String>[];
    final videoLabels = <String>[];
    final audioLabels = <String>[];
    final width = previewMode ? 1280 : 1920;
    final height = previewMode ? 720 : 1080;

    for (var index = 0; index < videos.length; index++) {
      final clip = videos[index];
      final label = 'v$index';
      var chain = '[$index:v:0]trim=duration=${clip.duration.toStringAsFixed(3)},'
          'setpts=PTS-STARTPTS,'
          'scale=$width:$height:force_original_aspect_ratio=decrease,'
          'pad=$width:$height:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30';

      final amount = clip.intensity.clamp(0.0, 1.0);
      switch (clip.effect) {
        case 'mono':
          chain += ',hue=s=${(1 - amount).toStringAsFixed(2)}';
          break;
        case 'warm':
          chain += ',colorbalance=rs=${(0.10 * amount).toStringAsFixed(3)}'
              ':gs=${(0.025 * amount).toStringAsFixed(3)}'
              ':bs=${(-0.10 * amount).toStringAsFixed(3)}';
          break;
        case 'cool':
          chain += ',colorbalance=rs=${(-0.10 * amount).toStringAsFixed(3)}'
              ':gs=${(0.015 * amount).toStringAsFixed(3)}'
              ':bs=${(0.10 * amount).toStringAsFixed(3)}';
          break;
        case 'vivid':
          chain += ',eq=saturation=${(1 + 0.7 * amount).toStringAsFixed(2)}'
              ':contrast=${(1 + 0.10 * amount).toStringAsFixed(2)}';
          break;
      }
      filters.add('$chain[$label]');
      videoLabels.add('[$label]');
    }
    filters.add(
      '${videoLabels.join()}concat=n=${videos.length}:v=1:a=0[vout]',
    );

    // A linked item on AUDIO represents the sound from its matching video.
    // Avoid mixing that source a second time from the VIDEO item.
    var videoCursor = 0.0;
    for (var index = 0; index < videos.length; index++) {
      final clip = videos[index];
      final hasLinkedLane = audios.any((audio) =>
          audio.linkedAudio &&
          audio.mediaPath == clip.mediaPath &&
          (audio.start - clip.start).abs() < 0.02);
      if (!clip.isImage &&
          await hasAudio(clip.mediaPath) &&
          !hasLinkedLane) {
        final label = 'va$index';
        final delay = (videoCursor * 1000).round();
        filters.add('[$index:a:0]atrim=duration=${clip.duration.toStringAsFixed(3)},'
            'asetpts=PTS-STARTPTS,adelay=$delay|$delay,volume=1[$label]');
        audioLabels.add('[$label]');
      }
      videoCursor += clip.duration;
    }

    for (var index = 0; index < audios.length; index++) {
      final clip = audios[index];
      final input = videos.length + index;
      if (!await hasAudio(clip.mediaPath)) continue;
      final label = 'a$index';
      final delay = (clip.start * 1000).round();
      filters.add('[$input:a:0]atrim=duration=${clip.duration.toStringAsFixed(3)},'
          'asetpts=PTS-STARTPTS,adelay=$delay|$delay[$label]');
      audioLabels.add('[$label]');
    }

    if (audioLabels.isNotEmpty) {
      filters.add(
        '${audioLabels.join()}amix=inputs=${audioLabels.length}:'
        'duration=longest:dropout_transition=2,alimiter=limit=0.95[aout]',
      );
    }

    args.addAll([
      '-filter_complex', filters.join(';'),
      '-map', '[vout]',
      if (audioLabels.isNotEmpty) ...['-map', '[aout]'],
      '-c:v', 'libx264',
      '-preset', previewMode ? 'ultrafast' : 'medium',
      '-crf', previewMode ? '29' : '20',
      '-pix_fmt', 'yuv420p',
      if (audioLabels.isNotEmpty) ...['-c:a', 'aac', '-b:a', '192k'],
      '-movflags', '+faststart',
      outputPath,
    ]);

    onProgress(previewMode
        ? 'Собираю preview последовательности…'
        : 'Рендерю видео и применяю эффекты…');
    final result = await Process.run('ffmpeg', args);
    if (result.exitCode != 0) {
      final details = '${result.stderr}'.trim();
      throw Exception(
        details.isEmpty ? 'FFmpeg завершился с кодом ${result.exitCode}' : details,
      );
    }
    return ExportResult(
      outputPath: outputPath,
      message: previewMode
          ? 'Preview готово.'
          : 'Экспорт завершён: $outputPath',
    );
  }
}
