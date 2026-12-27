import 'dart:io';

import 'package:flutter/material.dart';

import '../app.dart';
import '../models/timeline_clip.dart';
import '../services/media_tools.dart';

class TimelinePanel extends StatelessWidget {
  const TimelinePanel({
    super.key,
    required this.clips,
    required this.selectedId,
    required this.onDrop,
    required this.onSelect,
    required this.onMove,
    required this.onResize,
    required this.onDelete,
    required this.onSplit,
    required this.onPlay,
    this.preparingPreview = false,
    this.playheadSeconds = 0,
  });

  final List<TimelineClip> clips;
  final String? selectedId;
  final void Function(String, int, double) onDrop;
  final ValueChanged<TimelineClip> onSelect;
  final void Function(TimelineClip, double) onMove;
  final void Function(TimelineClip, double) onResize;
  final VoidCallback onDelete;
  final VoidCallback onSplit;
  final VoidCallback onPlay;
  final bool preparingPreview;
  final double playheadSeconds;

  static const double pixelsPerSecond = 58;
  static const double labelWidth = 94;
  static const double laneHeight = 74;

  @override
  Widget build(BuildContext context) {
    final end = clips.fold<double>(
      30,
      (value, clip) => value > clip.start + clip.duration + 5
          ? value
          : clip.start + clip.duration + 5,
    );
    final timelineWidth = end * pixelsPerSecond;

    return Container(
      height: 520,
      decoration: const BoxDecoration(
        color: CutClubColors.panel,
        border: Border(top: BorderSide(color: CutClubColors.border)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: Row(
              children: [
                const SizedBox(width: 16),
                const Icon(Icons.view_timeline_outlined,
                    color: CutClubColors.violet, size: 17),
                const SizedBox(width: 9),
                const Text('TIMELINE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    )),
                const SizedBox(width: 10),
                Text('${clips.length} clips',
                    style: const TextStyle(
                      fontSize: 10,
                      color: CutClubColors.textMuted,
                    )),
                const Spacer(),
                IconButton(
                  tooltip: 'Split selected clip into two equal parts',
                  onPressed: selectedId == null ? null : onSplit,
                  icon: const Icon(Icons.content_cut, size: 18),
                ),
                OutlinedButton.icon(
                  onPressed: preparingPreview ||
                          clips.where((clip) => clip.isVideo).isEmpty
                      ? null
                      : onPlay,
                  icon: preparingPreview
                      ? const SizedBox(
                          width: 13,
                          height: 13,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow_rounded, size: 17),
                  label: Text(
                    preparingPreview ? 'BUILDING PREVIEW' : 'PLAY TIMELINE',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: CutClubColors.mint,
                    side: const BorderSide(color: CutClubColors.mint),
                    textStyle: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Delete selected clip',
                  onPressed: selectedId == null ? null : onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          SizedBox(
            height: 24,
            child: Row(
              children: [
                const SizedBox(
                  width: labelWidth,
                  child: Center(
                    child: Text('TRACK',
                        style: TextStyle(
                          color: CutClubColors.textMuted,
                          fontSize: 8,
                          letterSpacing: 1,
                        )),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: timelineWidth,
                      child: Row(
                        children: List.generate(
                          (end / 5).ceil(),
                          (index) => SizedBox(
                            width: pixelsPerSecond * 5,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('${index * 5}s',
                                  style: const TextStyle(
                                    color: CutClubColors.textMuted,
                                    fontSize: 9,
                                  )),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: labelWidth + timelineWidth,
                  child: Column(
                    children: [
                      _buildLane(0, 'V1', CutClubColors.violet, timelineWidth),
                      _buildLane(2, 'V2', const Color(0xFF66A5FF), timelineWidth),
                      _buildLane(3, 'V3', const Color(0xFFB18AE8), timelineWidth),
                      _buildLane(1, 'A1', CutClubColors.mint, timelineWidth),
                      _buildLane(4, 'A2', const Color(0xFFE0A85C), timelineWidth),
                      _buildLane(5, 'A3', const Color(0xFFD47CB5), timelineWidth),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLane(
    int track,
    String title,
    Color color,
    double width,
  ) {
    final items = clips.where((clip) => clip.track == track).toList();
    final icon = switch (track) {
      1 || 4 || 5 => Icons.graphic_eq,
      2 || 3 => Icons.layers_outlined,
      _ => Icons.movie_outlined,
    };
    final emptyMessage = switch (track) {
      1 || 4 || 5 => 'Drop audio files here',
      2 || 3 => 'Drop images or videos here as overlays',
      _ => 'Drop video clips or still images here',
    };

    return SizedBox(
      height: laneHeight,
      child: Row(
        children: [
          Container(
            width: labelWidth,
            height: laneHeight,
            decoration: const BoxDecoration(
              color: CutClubColors.panelRaised,
              border: Border(
                top: BorderSide(color: CutClubColors.border),
                right: BorderSide(color: CutClubColors.border),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(height: 4),
                Text(title,
                    style: TextStyle(
                      color: color,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.9,
                    )),
              ],
            ),
          ),
          Builder(
            builder: (laneContext) => DragTarget<String>(
              onWillAcceptWithDetails: (details) {
                if (track == 2 || track == 3) {
                  return TimelineClip.isImagePath(details.data) ||
                      TimelineClip.videoExtensions.contains(
                        TimelineClip.extensionOf(details.data),
                      );
                }
                if (track == 1 || track >= 4) {
                  return TimelineClip.isAudioPath(details.data) ||
                      !TimelineClip.isImagePath(details.data);
                }
                return !TimelineClip.isAudioPath(details.data);
              },
              onAcceptWithDetails: (details) {
                final box = laneContext.findRenderObject() as RenderBox;
                final local = box.globalToLocal(details.offset);
                onDrop(
                  details.data,
                  track,
                  (local.dx / pixelsPerSecond).clamp(0, 99999).toDouble(),
                );
              },
              builder: (context, candidates, _) => Container(
                width: width,
                height: laneHeight,
                decoration: BoxDecoration(
                  color: candidates.isNotEmpty
                      ? color.withValues(alpha: 0.10)
                      : const Color(0xFF0D1118),
                  border: const Border(
                    top: BorderSide(color: CutClubColors.border),
                  ),
                ),
                child: CustomPaint(
                  painter: _TimelineGridPainter(width),
                  child: Stack(
                    children: [
                      if (playheadSeconds >= 0 && playheadSeconds * pixelsPerSecond <= width)
                        Positioned(
                          left: playheadSeconds * pixelsPerSecond - 1,
                          top: 0,
                          bottom: 0,
                          child: Container(width: 2, color: const Color(0xFFFF5B68)),
                        ),
                      if (items.isEmpty)
                        Positioned(
                          left: 14,
                          top: 29,
                          child: Text(
                            candidates.isNotEmpty
                                ? 'RELEASE TO ADD $title'
                                : emptyMessage,
                            style: TextStyle(
                              color: color.withValues(alpha: 0.55),
                              fontSize: 8,
                              letterSpacing: 0.25,
                            ),
                          ),
                        ),
                      for (final clip in items)
                        Positioned(
                          left: clip.start * pixelsPerSecond,
                          top: 9,
                          width: (clip.duration * pixelsPerSecond)
                              .clamp(60.0, width)
                              .toDouble(),
                          height: 56,
                          child: _TimelineClipTile(
                            clip: clip,
                            color: color,
                            selected: clip.id == selectedId,
                            onSelect: () => onSelect(clip),
                            onMove: (delta) => onMove(
                              clip,
                              (clip.start + delta / pixelsPerSecond)
                                  .clamp(0, 99999)
                                  .toDouble(),
                            ),
                            onResize: (delta) => onResize(
                              clip,
                              (clip.duration + delta / pixelsPerSecond)
                                  .clamp(0.5, 99999)
                                  .toDouble(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineGridPainter extends CustomPainter {
  const _TimelineGridPainter(this.width);

  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final minor = Paint()
      ..color = CutClubColors.border.withValues(alpha: 0.34)
      ..strokeWidth = 1;
    final major = Paint()
      ..color = CutClubColors.border.withValues(alpha: 0.75)
      ..strokeWidth = 1;
    const step = TimelinePanel.pixelsPerSecond;
    for (var index = 0; index * step <= width; index++) {
      final x = index * step;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        index % 5 == 0 ? major : minor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimelineGridPainter oldDelegate) =>
      oldDelegate.width != width;
}

class _TimelineClipTile extends StatelessWidget {
  const _TimelineClipTile({
    required this.clip,
    required this.color,
    required this.selected,
    required this.onSelect,
    required this.onMove,
    required this.onResize,
  });

  final TimelineClip clip;
  final Color color;
  final bool selected;
  final VoidCallback onSelect;
  final ValueChanged<double> onMove;
  final ValueChanged<double> onResize;

  @override
  Widget build(BuildContext context) {
    final audio = clip.isAudio;
    final isImage = clip.isImage;
    final icon = audio
        ? Icons.graphic_eq
        : clip.isVideoOverlay
            ? Icons.layers_outlined
            : isImage
                ? Icons.image_outlined
                : Icons.movie_outlined;
    return GestureDetector(
      onTap: onSelect,
      onHorizontalDragUpdate: (details) => onMove(details.delta.dx),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: color.withValues(alpha: selected ? 0.32 : 0.20),
          border: Border.all(
            color: selected ? Colors.white : color.withValues(alpha: 0.75),
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!audio)
              FutureBuilder<File?>(
                future: MediaTools.thumbnailFile(clip.mediaPath),
                builder: (context, snapshot) => snapshot.data == null
                    ? const SizedBox.shrink()
                    : Opacity(
                        opacity: selected ? 0.75 : 0.52,
                        child: Image.file(snapshot.data!, fit: BoxFit.cover),
                      ),
              )
            else
              FutureBuilder<File?>(
                future: MediaTools.waveformFile(clip.mediaPath),
                builder: (context, snapshot) => snapshot.data == null
                    ? const SizedBox.shrink()
                    : Opacity(
                        opacity: 0.95,
                        child: Image.file(snapshot.data!, fit: BoxFit.fill),
                      ),
              ),
            if (!audio)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.05),
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),
            Row(
              children: [
                const SizedBox(width: 7),
                Icon(icon, size: 13, color: Colors.white),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    clip.mediaPath.split(Platform.pathSeparator).last,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      shadows: [Shadow(blurRadius: 3, color: Colors.black)],
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) =>
                      onResize(details.delta.dx),
                  child: const SizedBox(
                    width: 18,
                    child: Center(
                      child: Icon(Icons.drag_handle,
                          size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
