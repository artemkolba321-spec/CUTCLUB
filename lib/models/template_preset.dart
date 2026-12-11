import 'timeline_clip.dart';

class TemplatePreset {
  const TemplatePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.target,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String target;

  bool canApplyTo(TimelineClip clip) {
    if (target == 'audio') return clip.isAudio;
    if (target == 'video') return clip.isVideo || clip.isVideoOverlay;
    return true;
  }

  void applyTo(TimelineClip clip) {
    switch (id) {
      case 'warm-film':
        clip.effect = 'warm';
        clip.intensity = 0.72;
        clip.fadeIn = 0.25;
        clip.fadeOut = 0.25;
        break;
      case 'mono-film':
        clip.effect = 'mono';
        clip.intensity = 1;
        break;
      case 'vivid-pop':
        clip.effect = 'vivid';
        clip.intensity = 0.78;
        break;
      case 'soft-intro':
        clip.fadeIn = 1.0;
        clip.fadeOut = 0.4;
        break;
      case 'clean-voice':
        clip.eqEnabled = true;
        clip.eqLowDb = -2.0;
        clip.eqMidDb = 1.5;
        clip.eqHighDb = 2.5;
        clip.deEsserEnabled = true;
        clip.deEsserIntensity = 0.45;
        clip.expanderEnabled = true;
        clip.expanderThresholdDb = -46;
        clip.expanderRatio = 1.35;
        clip.compressorEnabled = true;
        clip.compressorThresholdDb = -22;
        clip.compressorRatio = 2.5;
        clip.compressorAttackMs = 12;
        clip.compressorReleaseMs = 160;
        clip.compressorMakeup = 1.4;
        break;
      case 'podcast-voice':
        clip.eqEnabled = true;
        clip.eqLowDb = 1.5;
        clip.eqMidDb = 2.5;
        clip.eqHighDb = 1.0;
        clip.deEsserEnabled = true;
        clip.deEsserIntensity = 0.55;
        clip.expanderEnabled = false;
        clip.compressorEnabled = true;
        clip.compressorThresholdDb = -24;
        clip.compressorRatio = 3.5;
        clip.compressorAttackMs = 8;
        clip.compressorReleaseMs = 140;
        clip.compressorMakeup = 1.7;
        break;
    }
  }

  static const builtIns = <TemplatePreset>[
    TemplatePreset(
      id: 'warm-film',
      name: 'Warm Film',
      description: 'Тёплый кинематографичный цвет и мягкие fade-переходы.',
      category: 'VIDEO',
      target: 'video',
    ),
    TemplatePreset(
      id: 'mono-film',
      name: 'Mono Film',
      description: 'Контрастный чёрно-белый образ.',
      category: 'VIDEO',
      target: 'video',
    ),
    TemplatePreset(
      id: 'vivid-pop',
      name: 'Vivid Pop',
      description: 'Более насыщенная картинка и выразительный контраст.',
      category: 'VIDEO',
      target: 'video',
    ),
    TemplatePreset(
      id: 'soft-intro',
      name: 'Soft Intro',
      description: 'Плавное появление и затухание клипа.',
      category: 'VIDEO',
      target: 'video',
    ),
    TemplatePreset(
      id: 'clean-voice',
      name: 'Clean Voice',
      description: 'EQ, de-esser, expander и мягкая компрессия речи.',
      category: 'AUDIO',
      target: 'audio',
    ),
    TemplatePreset(
      id: 'podcast-voice',
      name: 'Podcast Voice',
      description: 'Плотный голос с присутствием и контролем пиков.',
      category: 'AUDIO',
      target: 'audio',
    ),
  ];
}
