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
    required this.onPlay,
    this.preparingPreview = false,
  });

  final List<TimelineClip> clips;
  final String? selectedId;
  final void Function(String, int, double) onDrop;
  final ValueChanged<TimelineClip> onSelect;
  final void Function(TimelineClip, double) onMove;
  final void Function(TimelineClip, double) onResize;
  final VoidCallback onDelete;
  final VoidCallback onPlay;
  final bool preparingPreview;

  static const double pixelsPerSecond = 58;
  static const double labelWidth = 94;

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
      height: 258,
      decoration: const BoxDecoration(
        color: CutClubColors.panel,
        border: Border(top: BorderSide(color: CutClubColors.border)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 48,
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
                OutlinedButton.icon(
                  onPressed: preparingPreview ||
                          clips.where((clip) => !clip.isAudio).isEmpty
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
                    minimumSize: const Size(0, 34),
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
            height: 28,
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
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: labelWidth + timelineWidth,
                child: Column(
                  children: [
                    _buildLane(
                      context,
                      0,
                      'VIDEO',
                      CutClubColors.violet,
                      timelineWidth,
                    ),
                    _buildLane(
                      context,
                      1,
                      'AUDIO',
                      CutClubColors.mint,
                      timelineWidth,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLane(
    BuildContext context,
    int track,
    String title,
    Color color,
    double width,
  ) {
    final items =
        clips.where((clip) => clip.isAudio == (track == 1)).toList();
    return SizedBox(
      height: 88,
      child: Row(
        children: [
          Container(
            width: labelWidth,
            height: 88,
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
                Icon(
                  track == 0 ? Icons.movie_outlined : Icons.graphic_eq,
                  color: color,
                  size: 17,
                ),
                const SizedBox(height: 5),
                Text(title,
                    style: TextStyle(
                      color: color,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    )),
              ],
            ),
          ),
          Builder(
            builder: (laneContext) => DragTarget<String>(
              onWillAcceptWithDetails: (_) => true,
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
                height: 88,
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
                      if (items.isEmpty)
                        Positioned(
                          left: 14,
                          top: 34,
                          child: Text(
                            candidates.isNotEmpty
                                ? 'RELEASE TO ADD $title'
                                : track == 0
                                    ? 'Drop video clips here'
                                    : 'Drop audio files or video sound here',
                            style: TextStyle(
                              color: color.withValues(alpha: 0.55),
                              fontSize: 9,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      for (final clip in items)
                        Positioned(
                          left: clip.start * pixelsPerSecond,
                          top: 13,
                          width: (clip.duration * pixelsPerSecond)
                              .clamp(60.0, width)
                              .toDouble(),
                          height: 62,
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
                Icon(
                  audio
                      ? Icons.graphic_eq
                      : clip.isImage
                          ? Icons.image_outlined
                          : Icons.movie_outlined,
                  size: 13,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    clip.mediaPath.split(Platform.pathSeparator).last,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9,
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
