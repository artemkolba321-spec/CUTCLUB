import 'dart:io';
import 'dart:math' as math;

import '../models/timeline_clip.dart';

class ExportResult {
  const ExportResult({required this.outputPath, required this.message});

  final String outputPath;
  final String message;
}

class MediaTools {
  static final Map<String, Future<File?>> _visualCache = {};

  static Future<File?> previewImageFile(String path) {
    return _visualCache.putIfAbsent('image-preview:$path', () async {
      try {
        final source = File(path);
        if (!await source.exists()) return null;
        final target = File(
          '${Directory.systemTemp.path}/cutclub_${path.hashCode}_preview.jpg',
        );
        if (await target.exists() && await target.length() > 0) return target;
        final result = await Process.run('ffmpeg', [
          '-y', '-i', path, '-frames:v', '1',
          '-vf', 'scale=1600:900:force_original_aspect_ratio=decrease',
          '-q:v', '2', target.path,
        ]);
        if (result.exitCode == 0 &&
            await target.exists() &&
            await target.length() > 0) {
          return target;
        }
        return source;
      } catch (_) {
        return File(path).existsSync() ? File(path) : null;
      }
    });
  }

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

  static String _audioFilterChain(TimelineClip clip) {
    final filters = <String>[];

    if (clip.eqEnabled) {
      filters.addAll([
        'equalizer=f=120:t=q:w=0.85:g=${clip.eqLowDb.toStringAsFixed(2)}',
        'equalizer=f=1200:t=q:w=1.0:g=${clip.eqMidDb.toStringAsFixed(2)}',
        'equalizer=f=8500:t=q:w=0.8:g=${clip.eqHighDb.toStringAsFixed(2)}',
      ]);
    }

    if (clip.deEsserEnabled) {
      final intensity = clip.deEsserIntensity.clamp(0.0, 1.0);
      filters.add('deesser=i=${intensity.toStringAsFixed(2)}:m=0.5:f=0.5');
    }

    if (clip.expanderEnabled) {
      final threshold = clip.expanderThresholdDb.clamp(-70.0, -10.0);
      final ratio = clip.expanderRatio.clamp(1.0, 4.0);
      final lowerOutput = threshold + (-80.0 - threshold) * ratio;
      filters.add(
        'compand=attacks=5:decays=120:points='
        '-80/${lowerOutput.toStringAsFixed(1)}|'
        '${threshold.toStringAsFixed(1)}/${threshold.toStringAsFixed(1)}|0/0',
      );
    }

    if (clip.compressorEnabled) {
      final threshold = math.pow(
        10,
        clip.compressorThresholdDb.clamp(-36.0, -3.0) / 20,
      ).toDouble();
      filters.add(
        'acompressor=threshold=${threshold.toStringAsFixed(5)}'
        ':ratio=${clip.compressorRatio.clamp(1.0, 12.0).toStringAsFixed(2)}'
        ':attack=${clip.compressorAttackMs.clamp(1.0, 200.0).toStringAsFixed(0)}'
        ':release=${clip.compressorReleaseMs.clamp(20.0, 1000.0).toStringAsFixed(0)}'
        ':makeup=${clip.compressorMakeup.clamp(1.0, 4.0).toStringAsFixed(2)}',
      );
    }

    return filters.join(',');
  }

  static String _videoEffectChain(TimelineClip clip) {
    final filters = <String>[];
    final amount = clip.intensity.clamp(0.0, 1.0);

    switch (clip.effect) {
      case 'mono':
        filters.add('hue=s=${(1 - amount).toStringAsFixed(2)}');
        break;
      case 'warm':
        filters.add(
          'colorbalance=rs=${(0.10 * amount).toStringAsFixed(3)}'
          ':gs=${(0.025 * amount).toStringAsFixed(3)}'
          ':bs=${(-0.10 * amount).toStringAsFixed(3)}',
        );
        break;
      case 'cool':
        filters.add(
          'colorbalance=rs=${(-0.10 * amount).toStringAsFixed(3)}'
          ':gs=${(0.015 * amount).toStringAsFixed(3)}'
          ':bs=${(0.10 * amount).toStringAsFixed(3)}',
        );
        break;
      case 'vivid':
        filters.add(
          'eq=saturation=${(1 + 0.7 * amount).toStringAsFixed(2)}'
          ':contrast=${(1 + 0.10 * amount).toStringAsFixed(2)}',
        );
        break;
    }
    return filters.join(',');
  }

  static Future<ExportResult> exportProject({
    required List<TimelineClip> clips,
    required String outputPath,
    required void Function(String) onProgress,
    bool previewMode = false,
  }) async {
    final videos = clips.where((clip) => clip.isVideo).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final overlays = clips.where((clip) => clip.isVideoOverlay).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final audios = clips.where((clip) => clip.isAudio).toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    if (videos.isEmpty) {
      throw Exception('Добавьте видео или изображение на дорожку VIDEO.');
    }
    final missing = clips.where((clip) => !File(clip.mediaPath).existsSync());
    if (missing.isNotEmpty) {
      throw Exception('Файл не найден: ${missing.first.mediaPath}');
    }

    final inputs = [...videos, ...overlays, ...audios];
    final args = <String>['-y'];
    for (final clip in inputs) {
      if (clip.isImage) {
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
      final effects = _videoEffectChain(clip);
      if (effects.isNotEmpty) chain += ',$effects';
      final fadeIn = clip.fadeIn.clamp(0.0, 3.0);
      final fadeOut = clip.fadeOut.clamp(0.0, 3.0);
      if (fadeIn > 0) {
        chain += ',fade=t=in:st=0:d=${fadeIn.toStringAsFixed(2)}';
      }
      if (fadeOut > 0) {
        final start = (clip.duration - fadeOut).clamp(0.0, clip.duration);
        chain += ',fade=t=out:st=${start.toStringAsFixed(2)}:d=${fadeOut.toStringAsFixed(2)}';
      }
      filters.add('$chain[$label]');
      videoLabels.add('[$label]');
    }
    filters.add(
      '${videoLabels.join()}concat=n=${videos.length}:v=1:a=0[vbase]',
    );

    var currentVideoLabel = 'vbase';
    for (var index = 0; index < overlays.length; index++) {
      final clip = overlays[index];
      final inputIndex = videos.length + index;
      final overlayLabel = 'overlay$index';
      final outputLabel = 'vcomp$index';
      final scale = clip.overlayScale.clamp(0.05, 1.5);
      final x = clip.overlayX.clamp(0.0, 1.0);
      final y = clip.overlayY.clamp(0.0, 1.0);
      final opacity = clip.overlayOpacity.clamp(0.0, 1.0);
      final start = clip.start.clamp(0.0, 999999.0);

      var overlayChain = '[$inputIndex:v:0]';
      if (!clip.isImage) {
        overlayChain +=
            'trim=duration=${clip.duration.toStringAsFixed(3)},'
            'setpts=PTS-STARTPTS,';
      }
      overlayChain += 'scale=iw*$scale:ih*$scale';
      final overlayEffects = _videoEffectChain(clip);
      if (overlayEffects.isNotEmpty) overlayChain += ',$overlayEffects';
      overlayChain += ',format=rgba,colorchannelmixer=aa=$opacity,'
          'setpts=PTS-STARTPTS+$start/TB[$overlayLabel]';
      filters.add(overlayChain);
      filters.add(
        '[$currentVideoLabel][$overlayLabel]'
        'overlay=x=(W-w)*$x:y=(H-h)*$y:eof_action=pass:shortest=0[$outputLabel]',
      );
      currentVideoLabel = outputLabel;
    }

    // Audio from video sources is kept on the AUDIO lane as a linked clip.
    // Avoid adding that same source twice.
    for (var index = 0; index < videos.length; index++) {
      final clip = videos[index];
      final hasLinkedLane = audios.any((audio) =>
          audio.linkedAudio &&
          audio.mediaPath == clip.mediaPath &&
          (audio.start - clip.start).abs() < 0.02);
      if (!clip.isImage && await hasAudio(clip.mediaPath) && !hasLinkedLane) {
        final label = 'va$index';
        final delay = (videos.take(index).fold<double>(
                  0,
                  (sum, item) => sum + item.duration,
                ) *
                1000)
            .round();
        filters.add(
          '[$index:a:0]atrim=duration=${clip.duration.toStringAsFixed(3)},'
          'asetpts=PTS-STARTPTS,adelay=$delay|$delay[$label]',
        );
        audioLabels.add('[$label]');
      }
    }

    final audioInputOffset = videos.length + overlays.length;
    for (var index = 0; index < audios.length; index++) {
      final clip = audios[index];
      if (!await hasAudio(clip.mediaPath)) continue;
      final input = audioInputOffset + index;
      final label = 'a$index';
      final delay = (clip.start * 1000).round();
      var chain = '[$input:a:0]atrim=duration=${clip.duration.toStringAsFixed(3)},'
          'asetpts=PTS-STARTPTS,adelay=$delay|$delay';
      final audioEffects = _audioFilterChain(clip);
      if (audioEffects.isNotEmpty) chain += ',$audioEffects';
      filters.add('$chain[$label]');
      audioLabels.add('[$label]');
    }

    if (audioLabels.isNotEmpty) {
      filters.add(
        '${audioLabels.join()}amix=inputs=${audioLabels.length}:'
        'duration=longest:dropout_transition=2,alimiter=limit=0.95[aout]',
      );
    }

    args.addAll([
      '-filter_complex',
      filters.join(';'),
      '-map',
      '[$currentVideoLabel]',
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
        : 'Рендерю видео, overlays, эффекты и звук…');
    final result = await Process.run('ffmpeg', args);
    if (result.exitCode != 0) {
      final details = '${result.stderr}'.trim();
      throw Exception(
        details.isEmpty
            ? 'FFmpeg завершился с кодом ${result.exitCode}'
            : details,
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
