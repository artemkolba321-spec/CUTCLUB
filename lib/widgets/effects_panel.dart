import 'package:flutter/material.dart';

import '../app.dart';
import '../models/timeline_clip.dart';

class EffectsPanel extends StatelessWidget {
  const EffectsPanel({
    super.key,
    required this.clip,
    required this.onChanged,
  });

  final TimelineClip? clip;
  final ValueChanged<TimelineClip> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = clip;
    if (selected == null || selected.isAudio) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune, size: 30, color: CutClubColors.textMuted),
              const SizedBox(height: 12),
              const Text('CLIP INSPECTOR',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  )),
              const SizedBox(height: 7),
              const Text(
                'Выбери видеоклип на таймлайне, чтобы настроить изображение.',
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
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('VIDEO LOOKS',
            style: TextStyle(
              color: CutClubColors.textMuted,
              fontSize: 9,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
            )),
        const SizedBox(height: 13),
        Text(
          selected.mediaPath.split('/').last,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),
        const Text('LOOK',
            style: TextStyle(
              fontSize: 9,
              color: CutClubColors.textMuted,
              letterSpacing: 1,
            )),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: selected.effect,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: const [
            DropdownMenuItem(value: 'none', child: Text('Original')),
            DropdownMenuItem(value: 'mono', child: Text('Black & White')),
            DropdownMenuItem(value: 'warm', child: Text('Warm Film')),
            DropdownMenuItem(value: 'cool', child: Text('Cool Tone')),
            DropdownMenuItem(value: 'vivid', child: Text('Vivid')),
          ],
          onChanged: (value) {
            if (value == null) return;
            selected.effect = value;
            onChanged(selected);
          },
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text('INTENSITY',
                  style: TextStyle(
                    fontSize: 9,
                    color: CutClubColors.textMuted,
                    letterSpacing: 1,
                  )),
            ),
            Text('${(selected.intensity * 100).round()}%',
                style: const TextStyle(
                  color: CutClubColors.mint,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
        Slider(
          value: selected.intensity.clamp(0.0, 1.0),
          onChanged: (value) {
            selected.intensity = value;
            onChanged(selected);
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: CutClubColors.panelRaised,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: CutClubColors.border),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome_outlined,
                  color: CutClubColors.mint, size: 17),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Настройка применяется к предпросмотру и учитывается при MP4-экспорте.',
                  style: TextStyle(
                    color: CutClubColors.textMuted,
                    fontSize: 10,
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
