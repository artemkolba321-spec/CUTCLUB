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

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                color: CutClubColors.textMuted,
                fontSize: 9,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w900,
              )),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _slider({
    required String label,
    required String value,
    required double current,
    required double min,
    required double max,
    required ValueChanged<double> onValue,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                    color: CutClubColors.textMuted,
                    fontSize: 10,
                  )),
            ),
            Text(value,
                style: const TextStyle(
                  color: CutClubColors.mint,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
        Slider(
          value: current.clamp(min, max),
          min: min,
          max: max,
          onChanged: onValue,
        ),
      ],
    );
  }

  Widget _toggle({
    required String title,
    required bool value,
    required ValueChanged<bool> onValue,
  }) {
    return SwitchListTile.adaptive(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(title,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      value: value,
      onChanged: onValue,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = clip;
    if (selected == null) {
      return const _InspectorEmpty(
        title: 'CLIP INSPECTOR',
        message: 'Выбери клип на таймлайне, чтобы открыть его настройки.',
      );
    }

    if (selected.isAudio) {
      return _buildAudio(selected);
    }
    return _buildVideo(selected);
  }

  Widget _buildAudio(TimelineClip selected) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('AUDIO PROCESSING',
            style: TextStyle(
              color: CutClubColors.mint,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            )),
        const SizedBox(height: 10),
        Text(
          selected.mediaPath.split('/').last,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        _section('EQUALIZER · 3 BAND', [
          _toggle(
            title: 'Enable EQ',
            value: selected.eqEnabled,
            onValue: (value) {
              selected.eqEnabled = value;
              onChanged(selected);
            },
          ),
          if (selected.eqEnabled) ...[
            _slider(
              label: 'Low · 120 Hz',
              value: '${selected.eqLowDb.toStringAsFixed(1)} dB',
              current: selected.eqLowDb,
              min: -12,
              max: 12,
              onValue: (value) {
                selected.eqLowDb = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Mid · 1.2 kHz',
              value: '${selected.eqMidDb.toStringAsFixed(1)} dB',
              current: selected.eqMidDb,
              min: -12,
              max: 12,
              onValue: (value) {
                selected.eqMidDb = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'High · 8.5 kHz',
              value: '${selected.eqHighDb.toStringAsFixed(1)} dB',
              current: selected.eqHighDb,
              min: -12,
              max: 12,
              onValue: (value) {
                selected.eqHighDb = value;
                onChanged(selected);
              },
            ),
          ],
        ]),
        _section('DE-ESSER', [
          _toggle(
            title: 'Reduce harsh S / SH sounds',
            value: selected.deEsserEnabled,
            onValue: (value) {
              selected.deEsserEnabled = value;
              onChanged(selected);
            },
          ),
          if (selected.deEsserEnabled)
            _slider(
              label: 'Intensity',
              value: '${(selected.deEsserIntensity * 100).round()}%',
              current: selected.deEsserIntensity,
              min: 0,
              max: 1,
              onValue: (value) {
                selected.deEsserIntensity = value;
                onChanged(selected);
              },
            ),
        ]),
        _section('EXPANDER', [
          _toggle(
            title: 'Reduce room noise between phrases',
            value: selected.expanderEnabled,
            onValue: (value) {
              selected.expanderEnabled = value;
              onChanged(selected);
            },
          ),
          if (selected.expanderEnabled) ...[
            _slider(
              label: 'Threshold',
              value: '${selected.expanderThresholdDb.round()} dB',
              current: selected.expanderThresholdDb,
              min: -60,
              max: -20,
              onValue: (value) {
                selected.expanderThresholdDb = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Ratio',
              value: '1:${selected.expanderRatio.toStringAsFixed(1)}',
              current: selected.expanderRatio,
              min: 1,
              max: 4,
              onValue: (value) {
                selected.expanderRatio = value;
                onChanged(selected);
              },
            ),
          ],
        ]),
        _section('COMPRESSOR', [
          _toggle(
            title: 'Control loud peaks',
            value: selected.compressorEnabled,
            onValue: (value) {
              selected.compressorEnabled = value;
              onChanged(selected);
            },
          ),
          if (selected.compressorEnabled) ...[
            _slider(
              label: 'Threshold',
              value: '${selected.compressorThresholdDb.round()} dB',
              current: selected.compressorThresholdDb,
              min: -36,
              max: -3,
              onValue: (value) {
                selected.compressorThresholdDb = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Ratio',
              value: '1:${selected.compressorRatio.toStringAsFixed(1)}',
              current: selected.compressorRatio,
              min: 1,
              max: 12,
              onValue: (value) {
                selected.compressorRatio = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Attack',
              value: '${selected.compressorAttackMs.round()} ms',
              current: selected.compressorAttackMs,
              min: 1,
              max: 200,
              onValue: (value) {
                selected.compressorAttackMs = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Release',
              value: '${selected.compressorReleaseMs.round()} ms',
              current: selected.compressorReleaseMs,
              min: 20,
              max: 1000,
              onValue: (value) {
                selected.compressorReleaseMs = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Make-up gain',
              value: '${selected.compressorMakeup.toStringAsFixed(1)}×',
              current: selected.compressorMakeup,
              min: 1,
              max: 4,
              onValue: (value) {
                selected.compressorMakeup = value;
                onChanged(selected);
              },
            ),
          ],
        ]),
        const _RenderNote(
          text: 'Аудиоэффекты применяются при Play Timeline и MP4-экспорте. Они сохраняются отдельно для каждого аудиоклипа.',
        ),
      ],
    );
  }

  Widget _buildVideo(TimelineClip selected) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          selected.isVideoOverlay ? 'OVERLAY & VIDEO LOOKS' : 'VIDEO LOOKS',
          style: const TextStyle(
            color: CutClubColors.violet,
            fontSize: 9,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 13),
        Text(
          selected.mediaPath.split('/').last,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),
        _section('COLOR LOOK', [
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
          const SizedBox(height: 12),
          _slider(
            label: 'Effect intensity',
            value: '${(selected.intensity * 100).round()}%',
            current: selected.intensity,
            min: 0,
            max: 1,
            onValue: (value) {
              selected.intensity = value;
              onChanged(selected);
            },
          ),
        ]),
        if (!selected.isVideoOverlay)
          _section('CLIP TRANSITIONS · FADE', [
            _slider(
              label: 'Fade In',
              value: '${selected.fadeIn.toStringAsFixed(1)} s',
              current: selected.fadeIn,
              min: 0,
              max: 3,
              onValue: (value) {
                selected.fadeIn = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Fade Out',
              value: '${selected.fadeOut.toStringAsFixed(1)} s',
              current: selected.fadeOut,
              min: 0,
              max: 3,
              onValue: (value) {
                selected.fadeOut = value;
                onChanged(selected);
              },
            ),
          ]),
        if (selected.isVideoOverlay)
          _section('IMAGE OVERLAY', [
            _slider(
              label: 'Size',
              value: '${(selected.overlayScale * 100).round()}%',
              current: selected.overlayScale,
              min: 0.05,
              max: 1.5,
              onValue: (value) {
                selected.overlayScale = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Horizontal position',
              value: '${(selected.overlayX * 100).round()}%',
              current: selected.overlayX,
              min: 0,
              max: 1,
              onValue: (value) {
                selected.overlayX = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Vertical position',
              value: '${(selected.overlayY * 100).round()}%',
              current: selected.overlayY,
              min: 0,
              max: 1,
              onValue: (value) {
                selected.overlayY = value;
                onChanged(selected);
              },
            ),
            _slider(
              label: 'Opacity',
              value: '${(selected.overlayOpacity * 100).round()}%',
              current: selected.overlayOpacity,
              min: 0,
              max: 1,
              onValue: (value) {
                selected.overlayOpacity = value;
                onChanged(selected);
              },
            ),
          ]),
        const _RenderNote(
          text: 'Параметры применяются при сборке preview и экспорте MP4.',
        ),
      ],
    );
  }
}

class _InspectorEmpty extends StatelessWidget {
  const _InspectorEmpty({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.tune, size: 30, color: CutClubColors.textMuted),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                )),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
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
}

class _RenderNote extends StatelessWidget {
  const _RenderNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CutClubColors.panelRaised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CutClubColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_outlined,
              color: CutClubColors.mint, size: 17),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: CutClubColors.textMuted,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
