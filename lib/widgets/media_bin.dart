import 'dart:io';

import 'package:flutter/material.dart';

import '../app.dart';
import '../models/timeline_clip.dart';

class MediaBin extends StatelessWidget {
  const MediaBin({
    super.key,
    required this.paths,
    required this.onImport,
    required this.onRemove,
    required this.onPreview,
    this.importing = false,
  });

  final List<String> paths;
  final VoidCallback onImport;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onPreview;
  final bool importing;

  String _name(String path) => path.split(Platform.pathSeparator).last;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CutClubColors.panel,
        border: Border(right: BorderSide(color: CutClubColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 12, 12),
            child: Row(
              children: [
                const Icon(Icons.video_library_outlined,
                    color: CutClubColors.violet, size: 18),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text('MEDIA POOL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      )),
                ),
                Text('${paths.length}',
                    style: const TextStyle(
                      color: CutClubColors.textMuted,
                      fontSize: 11,
                    )),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FilledButton.tonalIcon(
              onPressed: importing ? null : onImport,
              icon: importing
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add, size: 17),
              label: Text(importing ? 'IMPORTING…' : 'IMPORT MEDIA'),
              style: FilledButton.styleFrom(
                backgroundColor: CutClubColors.violet.withValues(alpha: 0.16),
                foregroundColor: const Color(0xFFD8CCFF),
                minimumSize: const Size.fromHeight(40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 22, 16, 8),
            child: Text('PROJECT FILES',
                style: TextStyle(
                  color: CutClubColors.textMuted,
                  fontSize: 9,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                )),
          ),
          Expanded(
            child: paths.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.video_collection_outlined,
                              size: 32,
                              color: CutClubColors.textMuted.withValues(alpha: 0.6)),
                          const SizedBox(height: 12),
                          const Text('Пока нет медиа',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 5),
                          const Text(
                            'Добавь видео, изображения или аудио, затем перетащи их на таймлайн.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: CutClubColors.textMuted,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(9, 0, 9, 14),
                    itemCount: paths.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final path = paths[index];
                      final exists = File(path).existsSync();
                      final audio = TimelineClip.isAudioPath(path);
                      final image = TimelineClip.isImagePath(path);
                      return Draggable<String>(
                        data: path,
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        feedback: Material(
                          color: Colors.transparent,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: CutClubColors.panelRaised,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: CutClubColors.violet),
                            ),
                            child: Text(_name(path),
                                style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: exists ? () => onPreview(path) : null,
                            borderRadius: BorderRadius.circular(9),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 9),
                              child: Row(
                                children: [
                                  Container(
                                    width: 35,
                                    height: 35,
                                    decoration: BoxDecoration(
                                      color: audio
                                          ? CutClubColors.mint.withValues(alpha: 0.12)
                                          : CutClubColors.violet.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      audio
                                          ? Icons.graphic_eq
                                          : image
                                              ? Icons.image_outlined
                                              : Icons.movie_outlined,
                                      color: !exists
                                          ? CutClubColors.danger
                                          : audio
                                              ? CutClubColors.mint
                                              : CutClubColors.violet,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _name(path),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          !exists
                                              ? 'FILE NOT FOUND'
                                              : audio
                                                  ? 'AUDIO FILE'
                                                  : image
                                                      ? 'IMAGE FILE'
                                                      : 'VIDEO FILE',
                                          style: const TextStyle(
                                            color: CutClubColors.textMuted,
                                            fontSize: 8,
                                            letterSpacing: 0.7,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Remove from project',
                                    onPressed: () => onRemove(path),
                                    icon: const Icon(Icons.close, size: 15),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(13),
            child: Row(
              children: [
                Icon(Icons.computer_outlined,
                    size: 13, color: CutClubColors.mint),
                SizedBox(width: 7),
                Text('LOCAL PROJECT',
                    style: TextStyle(
                      color: CutClubColors.textMuted,
                      fontSize: 9,
                      letterSpacing: 0.8,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
