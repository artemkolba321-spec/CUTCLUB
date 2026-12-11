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
        final target = File('${Directory.systemTemp.path}/cutclub_${path.hashCode}_thumb.jpg');
        if (await target.exists()) return target;
        final result = await Process.run('ffmpeg', ['-y','-ss','1','-i',path,'-frames:v','1','-vf','scale=240:-1','-q:v','5',target.path]);
        return result.exitCode == 0 && await target.exists() ? target : null;
      } catch (_) { return null; }
    });
  }

  static Future<File?> waveformFile(String path) {
    return _visualCache.putIfAbsent('wave:$path', () async {
      try {
        final target = File('${Directory.systemTemp.path}/cutclub_${path.hashCode}_wave.png');
        if (await target.exists()) return target;
        final result = await Process.run('ffmpeg', ['-y','-i',path,'-filter_complex','showwavespic=s=600x90:colors=0x65D6C5','-frames:v','1',target.path]);
        return result.exitCode == 0 && await target.exists() ? target : null;
      } catch (_) { return null; }
    });
  }

  static Future<Duration?> probeDuration(String path) async {
    try {
      final result = await Process.run('ffprobe', ['-v','error','-show_entries','format=duration','-of','default=noprint_wrappers=1:nokey=1',path]);
      if (result.exitCode != 0) return null;
      final seconds = double.tryParse('${result.stdout}'.trim());
      if (seconds == null || !seconds.isFinite || seconds <= 0) return null;
      return Duration(milliseconds: (seconds * 1000).round());
    } catch (_) { return null; }
  }

  static Future<bool> hasAudio(String path) async {
    try {
      final result = await Process.run('ffprobe', ['-v','error','-select_streams','a:0','-show_entries','stream=codec_type','-of','csv=p=0',path]);
      return result.exitCode == 0 && '${result.stdout}'.trim().isNotEmpty;
    } catch (_) { return false; }
  }

  static Future<ExportResult> exportProject({required List<TimelineClip> clips, required String outputPath, required void Function(String) onProgress}) async {
    final videos = clips.where((c) => !c.isAudio).toList()..sort((a,b) => a.start.compareTo(b.start));
    final audios = clips.where((c) => c.isAudio).toList()..sort((a,b) => a.start.compareTo(b.start));
    if (videos.isEmpty) throw Exception('Add at least one video clip to the VIDEO track.');
    final missing = clips.where((c) => !File(c.mediaPath).existsSync());
    if (missing.isNotEmpty) throw Exception('Missing media file: ${missing.first.mediaPath}');
    final args = <String>['-y'];
    final all = [...videos, ...audios];
    for (final clip in all) { args.addAll(['-i', clip.mediaPath]); }
    final filters = <String>[];
    final videoLabels = <String>[];
    for (var i=0; i<videos.length; i++) {
      final clip=videos[i]; final label='v$i';
      var chain='[$i:v:0]trim=duration=${clip.duration.toStringAsFixed(3)},setpts=PTS-STARTPTS,scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30';
      switch (clip.effect) {
        case 'mono': chain += ',hue=s=${(1 - clip.intensity.clamp(0, 1)).toStringAsFixed(2)}'; break;
        case 'warm': final amount=clip.intensity.clamp(0,1); chain += ',colorbalance=rs=${(0.10*amount).toStringAsFixed(3)}:gs=${(0.025*amount).toStringAsFixed(3)}:bs=${(-0.10*amount).toStringAsFixed(3)}'; break;
        case 'cool': final amount=clip.intensity.clamp(0,1); chain += ',colorbalance=rs=${(-0.10*amount).toStringAsFixed(3)}:gs=${(0.015*amount).toStringAsFixed(3)}:bs=${(0.10*amount).toStringAsFixed(3)}'; break;
        case 'vivid': final amount=clip.intensity.clamp(0,1); chain += ',eq=saturation=${(1+0.7*amount).toStringAsFixed(2)}:contrast=${(1+0.10*amount).toStringAsFixed(2)}'; break;
      }
      filters.add('$chain[$label]'); videoLabels.add('[$label]');
    }
    filters.add('${videoLabels.join()}concat=n=${videos.length}:v=1:a=0[vout]');
    final audioLabels=<String>[];
    for (var i=0; i<videos.length; i++) {
      final c=videos[i]; final label='va$i';
      if (await hasAudio(c.mediaPath)) {
        filters.add('[$i:a:0]atrim=duration=${c.duration.toStringAsFixed(3)},asetpts=PTS-STARTPTS,volume=1[$label]');
        audioLabels.add('[$label]');
      }
    }
    for (var i=0; i<audios.length; i++) {
      final c=audios[i]; final input=videos.length+i; final label='a$i'; final delay=(c.start*1000).round();
      filters.add('[$input:a:0]atrim=duration=${c.duration.toStringAsFixed(3)},asetpts=PTS-STARTPTS,adelay=$delay|$delay[$label]');
      audioLabels.add('[$label]');
    }
    if (audioLabels.isNotEmpty) filters.add('${audioLabels.join()}amix=inputs=${audioLabels.length}:duration=longest:dropout_transition=2,alimiter=limit=0.95[aout]');
    args.addAll(['-filter_complex',filters.join(';'),'-map','[vout]',if(audioLabels.isNotEmpty)...['-map','[aout]'],'-c:v','libx264','-preset','medium','-crf','20','-pix_fmt','yuv420p',if(audioLabels.isNotEmpty)...['-c:a','aac','-b:a','192k'],'-movflags','+faststart',outputPath]);
    onProgress('Rendering video and applying clip effects…');
    final result=await Process.run('ffmpeg',args);
    if(result.exitCode!=0){final details='${result.stderr}'.trim();throw Exception(details.isEmpty?'FFmpeg exited with ${result.exitCode}':details);}
    return ExportResult(outputPath:outputPath,message:'Export completed: $outputPath');
  }
}