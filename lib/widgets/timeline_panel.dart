import 'dart:io';

import 'package:flutter/material.dart';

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
  });

  final List<TimelineClip> clips;
  final String? selectedId;
  final void Function(String, int, double) onDrop;
  final ValueChanged<TimelineClip> onSelect;
  final void Function(TimelineClip, double) onMove;
  final void Function(TimelineClip, double) onResize;
  final VoidCallback onDelete;

  static const double pixelsPerSecond = 60;
  static const double labelWidth = 88;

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
      height: 230,
      color: const Color(0xFF101018),
      child: Column(
        children: [
          SizedBox(
            height: 36,
            child: Row(
              children: [
                const SizedBox(
                  width: labelWidth,
                  child: Center(
                    child: Text('TIMELINE',
                        style: TextStyle(fontSize: 10, color: Colors.grey)),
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
                          (i) => SizedBox(
                            width: pixelsPerSecond * 5,
                            child: Text('${i * 5}s',
                                style: const TextStyle(
                                    fontSize: 9, color: Colors.grey)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete selected clip',
                  onPressed: selectedId == null ? null : onDelete,
                  icon: const Icon(Icons.delete_outline),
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
                    _buildLane(context, 0, 'VIDEO', const Color(0xFF7254B8),
                        timelineWidth),
                    _buildLane(context, 1, 'AUDIO', const Color(0xFF287B70),
                        timelineWidth),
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
    final items = clips.where((clip) => clip.track == track).toList();
    return SizedBox(
      height: 82,
      child: Row(
        children: [
          Container(
            width: labelWidth,
            height: 82,
            alignment: Alignment.center,
            color: const Color(0xFF1A1A24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(track == 0 ? Icons.movie_outlined : Icons.graphic_eq,
                    color: color, size: 17),
                const SizedBox(height: 4),
                Text(title,
                    style: TextStyle(
                        fontSize: 9,
                        color: color,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Builder(
            builder: (laneContext) => DragTarget<String>(
              onWillAcceptWithDetails: (_) => true,
              onAcceptWithDetails: (details) {
                final box = laneContext.findRenderObject() as RenderBox;
                final local = box.globalToLocal(details.offset);
                onDrop(details.data, track,
                    (local.dx / pixelsPerSecond).clamp(0, 99999).toDouble());
              },
              builder: (context, candidates, _) => Container(
                width: width,
                height: 82,
                color: candidates.isNotEmpty
                    ? const Color(0xFF30264F)
                    : const Color(0xFF15151E),
                child: Stack(
                  children: [
                    for (final clip in items)
                      Positioned(
                        left: clip.start * pixelsPerSecond,
                        top: 12,
                        width: (clip.duration * pixelsPerSecond)
                            .clamp(55.0, width)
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
        ],
      ),
    );
  }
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
    return GestureDetector(
      onTap: onSelect,
      onHorizontalDragUpdate: (details) => onMove(details.delta.dx),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: color.withOpacity(selected ? 0.95 : 0.72),
          border: Border.all(color: selected ? Colors.white : color, width: 1),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!clip.isAudio)
              FutureBuilder<File?>(
                future: MediaTools.thumbnailFile(clip.mediaPath),
                builder: (context, snapshot) => snapshot.data == null
                    ? const SizedBox.shrink()
                    : Opacity(
                        opacity: 0.42,
                        child: Image.file(snapshot.data!, fit: BoxFit.cover),
                      ),
              )
            else
              FutureBuilder<File?>(
                future: MediaTools.waveformFile(clip.mediaPath),
                builder: (context, snapshot) => snapshot.data == null
                    ? const SizedBox.shrink()
                    : Opacity(
                        opacity: 0.9,
                        child: Image.file(snapshot.data!, fit: BoxFit.fill),
                      ),
              ),
            Row(
              children: [
                const SizedBox(width: 5),
                Icon(clip.isAudio ? Icons.graphic_eq : Icons.movie,
                    size: 12, color: Colors.white),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    clip.mediaPath.split(Platform.pathSeparator).last,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 9,
                        color: Colors.white,
                        fontWeight: FontWeight.w600),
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
                          size: 13, color: Colors.white),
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
