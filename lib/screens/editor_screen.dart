import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../models/project.dart';
import '../models/template_preset.dart';
import '../models/timeline_clip.dart';
import '../services/media_tools.dart';
import '../widgets/effects_panel.dart';
import '../widgets/media_bin.dart';
import '../widgets/timeline_panel.dart';
import '../widgets/video_preview.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.project,
    required this.onChanged,
  });

  final CutProject project;
  final Future<void> Function() onChanged;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  String inspectorTab = 'EFFECTS';
  String? selectedId;
  String? previewPath;
  bool importing = false;
  bool saving = false;
  bool renderingPreview = false;
  double playheadSeconds = 0;

  TimelineClip? get selected {
    for (final clip in widget.project.clips) {
      if (clip.id == selectedId) return clip;
    }
    if (previewPath != null) {
      return TimelineClip(
        id: 'preview',
        mediaPath: previewPath!,
        track: 0,
        start: 0,
      );
    }
    return null;
  }

  Future<void> _persist() async {
    if (mounted) setState(() => saving = true);
    try {
      await widget.onChanged();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _importMedia() async {
    setState(() => importing = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: TimelineClip.supportedMediaExtensions.toList(),
        allowMultiple: true,
      );
      if (result != null) {
        for (final file in result.files) {
          final path = file.path;
          if (path == null) continue;
          final extension = TimelineClip.extensionOf(path);
          if (!TimelineClip.supportedMediaExtensions.contains(extension)) {
            continue;
          }
          if (!widget.project.mediaPaths.contains(path)) {
            widget.project.mediaPaths.add(path);
          }
        }
        await _persist();
      }
    } catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось импортировать файлы: $exception')),
        );
      }
    }
    if (mounted) setState(() => importing = false);
  }

  Future<void> _dropMedia(
    String path,
    int requestedTrack,
    double start,
  ) async {
    final extension = TimelineClip.extensionOf(path);
    if (!TimelineClip.supportedMediaExtensions.contains(extension)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Этот формат файла не поддерживается.')),
      );
      return;
    }

    final isAudioFile = TimelineClip.isAudioPath(path);
    final isImageFile = TimelineClip.isImagePath(path);
    final duration = isImageFile ? null : await MediaTools.probeDuration(path);
    if (!mounted) return;
    final seconds = duration == null
        ? 5.0
        : (duration.inMilliseconds / 1000).clamp(0.5, 99999).toDouble();
    final hasEmbeddedAudio = !isAudioFile &&
        !isImageFile &&
        await MediaTools.hasAudio(path);
    if (!mounted) return;

    final targetTrack = isAudioFile
        ? (requestedTrack >= 4 ? requestedTrack : 1)
        : requestedTrack;
    if ((targetTrack == 1 || targetTrack >= 4) && !isAudioFile && !hasEmbeddedAudio) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isImageFile
              ? 'Картинку можно добавить на VIDEO или OVERLAY, не AUDIO.'
              : 'В этом видео не найден аудиопоток.'),
        ),
      );
      return;
    }

    final clipId = DateTime.now().microsecondsSinceEpoch.toString();
    final clip = TimelineClip(
      id: clipId,
      mediaPath: path,
      track: targetTrack,
      start: start,
      duration: seconds,
    );
    final companion = targetTrack == 0 && hasEmbeddedAudio
        ? TimelineClip(
            id: '${clipId}_audio',
            mediaPath: path,
            track: 1,
            start: start,
            duration: seconds,
            linkedAudio: true,
          )
        : null;

    setState(() {
      widget.project.clips.add(clip);
      if (companion != null) widget.project.clips.add(companion);
      selectedId = clip.id;
      previewPath = null;
    });
    await _persist();
  }

  Future<void> _removeMedia(String path) async {
    setState(() {
      widget.project.mediaPaths.remove(path);
      widget.project.clips.removeWhere((clip) => clip.mediaPath == path);
      if (previewPath == path) previewPath = null;
      if (!widget.project.clips.any((clip) => clip.id == selectedId)) {
        selectedId = null;
      }
    });
    await _persist();
  }

  Future<void> _deleteClip() async {
    setState(() {
      final removed = widget.project.clips
          .where((clip) => clip.id == selectedId)
          .toList();
      widget.project.clips.removeWhere((clip) {
        if (clip.id == selectedId) return true;
        if (removed.isEmpty) return false;
        final source = removed.first;
        final sameSource = clip.mediaPath == source.mediaPath &&
            (clip.start - source.start).abs() < 0.02;
        if (!sameSource) return false;
        return source.linkedAudio ? clip.isVideo : clip.linkedAudio;
      });
      selectedId = null;
    });
    await _persist();
  }


  Future<void> _splitSelectedClip() async {
    TimelineClip? clip;
    for (final item in widget.project.clips) {
      if (item.id == selectedId) {
        clip = item;
        break;
      }
    }
    if (clip == null || clip.duration < 1.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Для нарезки нужен клип длиной хотя бы 1 секунду.'),
        ),
      );
      return;
    }

    final target = clip;
    final firstDuration = target.duration / 2;
    final secondJson = target.toJson()
      ..['id'] = '${target.id}_${DateTime.now().microsecondsSinceEpoch}';
    final second = TimelineClip.fromJson(secondJson)
      ..start = target.start + firstDuration
      ..duration = target.duration - firstDuration;

    final linked = target.track == 0 || target.linkedAudio
        ? widget.project.clips.where((item) =>
            item.id != target.id &&
            item.mediaPath == target.mediaPath &&
            item.track != target.track &&
            (item.track == 0 || item.linkedAudio) &&
            (item.start - target.start).abs() < 0.02).toList()
        : <TimelineClip>[];

    setState(() {
      target.duration = firstDuration;
      widget.project.clips.add(second);
      for (final companion in linked) {
        final companionJson = companion.toJson()
          ..['id'] = '${companion.id}_${DateTime.now().microsecondsSinceEpoch}';
        final companionSecond = TimelineClip.fromJson(companionJson)
          ..start = companion.start + firstDuration
          ..duration = companion.duration - firstDuration;
        companion.duration = firstDuration;
        widget.project.clips.add(companionSecond);
      }
      selectedId = second.id;
      previewPath = null;
    });
    await _persist();
  }

  Future<void> _updateClip(TimelineClip clip) async {
    setState(() {});
    await _persist();
  }

  Future<void> _applyTemplate(TemplatePreset preset) async {
    final clip = selectedId == null ? null : selected;
    if (clip == null || !preset.canApplyTo(clip)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выбери совместимый аудио- или видеоклип на таймлайне.'),
        ),
      );
      return;
    }
    preset.applyTo(clip);
    await _updateClip(clip);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Пресет "${preset.name}" применён.')),
      );
    }
  }

  void _previewMedia(String path) {
    setState(() {
      previewPath = path;
      selectedId = null;
    });
  }

  Future<void> _playTimeline() async {
    if (renderingPreview) return;
    if (widget.project.clips.where((clip) => clip.isVideo).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавь видео на дорожку VIDEO.')),
      );
      return;
    }

    setState(() => renderingPreview = true);
    final output =
        '${Directory.systemTemp.path}/cutclub_preview_${widget.project.id}_${DateTime.now().microsecondsSinceEpoch}.mp4';
    try {
      await MediaTools.exportProject(
        clips: widget.project.clips,
        outputPath: output,
        previewMode: true,
        onProgress: (_) {},
      );
      if (!mounted) return;
      setState(() {
        selectedId = null;
        previewPath = output;
      });
    } catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Не удалось собрать preview: $exception'),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => renderingPreview = false);
    }
  }

  Future<void> _exportProject() async {
    if (widget.project.clips.where((clip) => clip.isVideo).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавь видео перед экспортом.')),
      );
      return;
    }

    final directory = await FilePicker.platform.getDirectoryPath();
    if (directory == null || !mounted) return;

    final fileName = widget.project.name
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final output = '$directory/$fileName.mp4';
    setState(() => saving = true);
    try {
      final result = await MediaTools.exportProject(
        clips: widget.project.clips,
        outputPath: output,
        onProgress: (_) {},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      }
    } catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка экспорта: $exception'),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    final leftWidth = mediaSize.width < 1100 ? 230.0 : 252.0;
    final rightWidth = mediaSize.width < 1100 ? 238.0 : 278.0;

    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: const BoxDecoration(
              color: CutClubColors.panel,
              border: Border(
                bottom: BorderSide(color: CutClubColors.border),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: CutClubColors.violet.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.content_cut,
                      color: CutClubColors.violet, size: 18),
                ),
                const SizedBox(width: 11),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CUT CLUB',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.7,
                        )),
                    const SizedBox(height: 3),
                    Text(widget.project.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
                const SizedBox(width: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: CutClubColors.mint.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(widget.project.format.toUpperCase(),
                      style: const TextStyle(
                        color: CutClubColors.mint,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      )),
                ),
                const Spacer(),
                if (saving)
                  const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.folder_open_outlined, size: 16),
                  label: const Text('PROJECTS'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: saving ? null : _exportProject,
                  icon: const Icon(Icons.file_upload_outlined, size: 16),
                  label: const Text('EXPORT MP4'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: leftWidth,
                  child: MediaBin(
                    paths: widget.project.mediaPaths,
                    onImport: _importMedia,
                    onRemove: _removeMedia,
                    onPreview: _previewMedia,
                    selectedClip: selectedId == null ? null : selected,
                    onApplyTemplate: _applyTemplate,
                    importing: importing,
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: VideoPreview(
                          clip: selected,
                          onPositionChanged: (position) {
                            final currentClip = selected;
                            final next = position.inMilliseconds / 1000 +
                                (currentClip?.start ?? 0);
                            if ((next - playheadSeconds).abs() >= 0.04 &&
                                mounted) {
                              setState(() => playheadSeconds = next);
                            }
                          },
                        ),
                      ),
                      TimelinePanel(
                        clips: widget.project.clips,
                        selectedId: selectedId,
                        onDrop: _dropMedia,
                        onSelect: (clip) {
                          setState(() {
                            selectedId = clip.id;
                            previewPath = null;
                            playheadSeconds = clip.start;
                          });
                        },
                        onMove: (clip, value) {
                          clip.start = value;
                          _updateClip(clip);
                        },
                        onResize: (clip, value) {
                          clip.duration = value;
                          _updateClip(clip);
                        },
                        onDelete: _deleteClip,
                        onSplit: _splitSelectedClip,
                        onPlay: _playTimeline,
                        preparingPreview: renderingPreview,
                        playheadSeconds: playheadSeconds,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: rightWidth,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: CutClubColors.panel,
                      border: Border(
                        left: BorderSide(color: CutClubColors.border),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 48,
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: CutClubColors.border),
                            ),
                          ),
                          child: Row(
                            children: [
                              _InspectorTab(
                                title: 'EFFECTS',
                                selected: inspectorTab == 'EFFECTS',
                                onTap: () =>
                                    setState(() => inspectorTab = 'EFFECTS'),
                              ),
                              _InspectorTab(
                                title: 'AI',
                                selected: inspectorTab == 'AI',
                                onTap: () =>
                                    setState(() => inspectorTab = 'AI'),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: inspectorTab == 'EFFECTS'
                              ? EffectsPanel(
                                  clip: selectedId == null ? null : selected,
                                  onChanged: _updateClip,
                                )
                              : const _AiPanel(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InspectorTab extends StatelessWidget {
  const _InspectorTab({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? CutClubColors.violet : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(title,
              style: TextStyle(
                color: selected ? Colors.white : CutClubColors.textMuted,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              )),
        ),
      ),
    );
  }
}

class _AiPanel extends StatelessWidget {
  const _AiPanel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome,
              color: CutClubColors.violet, size: 24),
          const SizedBox(height: 14),
          const Text('CUT CLUB AI',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 1.1,
              )),
          const SizedBox(height: 8),
          const Text(
            'AI-монтаж ещё не подключён к проекту. Панель появится здесь после подключения команд к монтажному движку.',
            style: TextStyle(
              color: CutClubColors.textMuted,
              fontSize: 11,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: CutClubColors.panelRaised,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: CutClubColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.construction_outlined,
                    color: CutClubColors.mint, size: 16),
                SizedBox(width: 8),
                Text('IN DEVELOPMENT',
                    style: TextStyle(
                      color: CutClubColors.mint,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
