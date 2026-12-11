import 'dart:io';

import 'package:flutter/material.dart';

import '../app.dart';
import '../models/template_preset.dart';
import '../models/timeline_clip.dart';

class MediaBin extends StatefulWidget {
  const MediaBin({
    super.key,
    required this.paths,
    required this.onImport,
    required this.onRemove,
    required this.onPreview,
    required this.selectedClip,
    required this.onApplyTemplate,
    this.importing = false,
  });

  final List<String> paths;
  final VoidCallback onImport;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onPreview;
  final TimelineClip? selectedClip;
  final ValueChanged<TemplatePreset> onApplyTemplate;
  final bool importing;

  @override
  State<MediaBin> createState() => _MediaBinState();
}

class _MediaBinState extends State<MediaBin> {
  String activeTab = 'MEDIA';
  String templateCategory = 'ALL';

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
            padding: const EdgeInsets.fromLTRB(13, 16, 13, 12),
            child: Row(
              children: [
                const Icon(Icons.video_library_outlined,
                    color: CutClubColors.violet, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('PROJECT BIN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      )),
                ),
                Text('${widget.paths.length}',
                    style: const TextStyle(
                      color: CutClubColors.textMuted,
                      fontSize: 10,
                    )),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Row(
              children: [
                _BinTab(
                  title: 'MEDIA',
                  selected: activeTab == 'MEDIA',
                  onTap: () => setState(() => activeTab = 'MEDIA'),
                ),
                _BinTab(
                  title: 'TEMPLATES',
                  selected: activeTab == 'TEMPLATES',
                  onTap: () => setState(() => activeTab = 'TEMPLATES'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: activeTab == 'MEDIA' ? _buildMedia() : _buildTemplates(),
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

  Widget _buildMedia() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: FilledButton.tonalIcon(
            onPressed: widget.importing ? null : widget.onImport,
            icon: widget.importing
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add, size: 17),
            label: Text(widget.importing ? 'IMPORTING…' : 'IMPORT MEDIA'),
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
          child: widget.paths.isEmpty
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
                  itemCount: widget.paths.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final path = widget.paths[index];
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
                          onTap: exists ? () => widget.onPreview(path) : null,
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
                                  onPressed: () => widget.onRemove(path),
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
      ],
    );
  }

  Widget _buildTemplates() {
    final presets = TemplatePreset.builtIns.where((preset) =>
        templateCategory == 'ALL' || preset.category == templateCategory);
    final selectedClip = widget.selectedClip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(11, 0, 11, 10),
          child: Wrap(
            spacing: 5,
            children: [
              for (final category in ['ALL', 'VIDEO', 'AUDIO'])
                ChoiceChip(
                  label: Text(category),
                  selected: templateCategory == category,
                  onSelected: (_) =>
                      setState(() => templateCategory = category),
                  visualDensity: VisualDensity.compact,
                  labelStyle: const TextStyle(fontSize: 9),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
            children: [
              if (selectedClip == null)
                const Padding(
                  padding: EdgeInsets.fromLTRB(5, 5, 5, 12),
                  child: Text(
                    'Выбери клип на таймлайне, затем нажми Apply у пресета.',
                    style: TextStyle(
                      color: CutClubColors.textMuted,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ),
              for (final preset in presets)
                _TemplateCard(
                  preset: preset,
                  enabled: selectedClip != null &&
                      preset.canApplyTo(selectedClip),
                  onApply: () => widget.onApplyTemplate(preset),
                ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: CutClubColors.panelRaised,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: CutClubColors.border),
                ),
                child: const Text(
                  'Built-in presets are local. External template libraries can be connected as a source after choosing a site with a permitted API or reuse licence.',
                  style: TextStyle(
                    color: CutClubColors.textMuted,
                    fontSize: 9,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BinTab extends StatelessWidget {
  const _BinTab({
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
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? CutClubColors.violet.withValues(alpha: 0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: selected ? CutClubColors.violet : CutClubColors.border,
            ),
          ),
          child: Text(title,
              style: TextStyle(
                color: selected ? Colors.white : CutClubColors.textMuted,
                fontSize: 8,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              )),
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.preset,
    required this.enabled,
    required this.onApply,
  });

  final TemplatePreset preset;
  final bool enabled;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final audio = preset.category == 'AUDIO';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: CutClubColors.panelRaised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CutClubColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                audio ? Icons.graphic_eq : Icons.auto_awesome,
                color: audio ? CutClubColors.mint : CutClubColors.violet,
                size: 15,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(preset.name,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    )),
              ),
              Text(preset.category,
                  style: const TextStyle(
                    color: CutClubColors.textMuted,
                    fontSize: 7,
                    letterSpacing: 0.6,
                  )),
            ],
          ),
          const SizedBox(height: 7),
          Text(preset.description,
              style: const TextStyle(
                color: CutClubColors.textMuted,
                fontSize: 9,
                height: 1.4,
              )),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: enabled ? onApply : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 28),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: const Text('APPLY'),
            ),
          ),
        ],
      ),
    );
  }
}
