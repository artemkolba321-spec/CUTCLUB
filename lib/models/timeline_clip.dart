class TimelineClip {
  TimelineClip({
    required this.id,
    required this.mediaPath,
    required this.track,
    required this.start,
    this.duration = 5,
    this.effect = 'none',
    this.intensity = 0.65,
    this.linkedAudio = false,
    this.eqEnabled = false,
    this.eqLowDb = 0,
    this.eqMidDb = 0,
    this.eqHighDb = 0,
    this.deEsserEnabled = false,
    this.deEsserIntensity = 0.4,
    this.expanderEnabled = false,
    this.expanderThresholdDb = -42,
    this.expanderRatio = 1.5,
    this.compressorEnabled = false,
    this.compressorThresholdDb = -18,
    this.compressorRatio = 3,
    this.compressorAttackMs = 15,
    this.compressorReleaseMs = 180,
    this.compressorMakeup = 1,
    this.overlayScale = 0.35,
    this.overlayX = 0.5,
    this.overlayY = 0.5,
    this.overlayOpacity = 1,
    this.fadeIn = 0,
    this.fadeOut = 0,
  });

  final String id;
  final String mediaPath;
  int track;
  double start;
  double duration;
  String effect;
  double intensity;
  bool linkedAudio;

  // Audio processing parameters. They are stored on audio clips, including
  // extracted audio companions created from video files.
  bool eqEnabled;
  double eqLowDb;
  double eqMidDb;
  double eqHighDb;
  bool deEsserEnabled;
  double deEsserIntensity;
  bool expanderEnabled;
  double expanderThresholdDb;
  double expanderRatio;
  bool compressorEnabled;
  double compressorThresholdDb;
  double compressorRatio;
  double compressorAttackMs;
  double compressorReleaseMs;
  double compressorMakeup;

  // Overlay placement is normalized to the free area of the base frame.
  double overlayScale;
  double overlayX;
  double overlayY;
  double overlayOpacity;

  // Clip-edge fades to/from black.
  double fadeIn;
  double fadeOut;

  static const audioExtensions = {
    'mp3', 'wav', 'flac', 'ogg', 'm4a', 'aac', 'opus',
  };

  static const imageExtensions = {
    'png', 'jpg', 'jpeg', 'webp', 'bmp', 'tif', 'tiff',
  };

  static const videoExtensions = {
    'mp4', 'mov', 'm4v', 'avi', 'mkv', 'webm', 'mpeg', 'mpg',
    '3gp', 'mts', 'm2ts', 'ts', 'wmv', 'flv', 'gif',
  };

  static const supportedMediaExtensions = {
    ...audioExtensions,
    ...imageExtensions,
    ...videoExtensions,
  };

  static String extensionOf(String path) =>
      path.split('.').last.toLowerCase();

  static bool isImagePath(String path) =>
      imageExtensions.contains(extensionOf(path));

  static bool isAudioPath(String path) =>
      audioExtensions.contains(extensionOf(path));

  bool get isAudio => track == 1 || track >= 4 || isAudioPath(mediaPath);
  bool get isVideoOverlay => track == 2 || track == 3;
  bool get isVideo => !isAudio && !isVideoOverlay;
  bool get isImage => !isAudio && isImagePath(mediaPath);

  Map<String, dynamic> toJson() => {
        'id': id,
        'mediaPath': mediaPath,
        'track': track,
        'start': start,
        'duration': duration,
        'effect': effect,
        'intensity': intensity,
        'linkedAudio': linkedAudio,
        'eqEnabled': eqEnabled,
        'eqLowDb': eqLowDb,
        'eqMidDb': eqMidDb,
        'eqHighDb': eqHighDb,
        'deEsserEnabled': deEsserEnabled,
        'deEsserIntensity': deEsserIntensity,
        'expanderEnabled': expanderEnabled,
        'expanderThresholdDb': expanderThresholdDb,
        'expanderRatio': expanderRatio,
        'compressorEnabled': compressorEnabled,
        'compressorThresholdDb': compressorThresholdDb,
        'compressorRatio': compressorRatio,
        'compressorAttackMs': compressorAttackMs,
        'compressorReleaseMs': compressorReleaseMs,
        'compressorMakeup': compressorMakeup,
        'overlayScale': overlayScale,
        'overlayX': overlayX,
        'overlayY': overlayY,
        'overlayOpacity': overlayOpacity,
        'fadeIn': fadeIn,
        'fadeOut': fadeOut,
      };

  factory TimelineClip.fromJson(Map<String, dynamic> json) => TimelineClip(
        id: json['id'] as String,
        mediaPath: json['mediaPath'] as String,
        track: (json['track'] as num?)?.toInt() ?? 0,
        start: (json['start'] as num?)?.toDouble() ?? 0,
        duration: (json['duration'] as num?)?.toDouble() ?? 5,
        effect: json['effect'] as String? ?? 'none',
        intensity: (json['intensity'] as num?)?.toDouble() ?? 0.65,
        linkedAudio: json['linkedAudio'] as bool? ?? false,
        eqEnabled: json['eqEnabled'] as bool? ?? false,
        eqLowDb: (json['eqLowDb'] as num?)?.toDouble() ?? 0,
        eqMidDb: (json['eqMidDb'] as num?)?.toDouble() ?? 0,
        eqHighDb: (json['eqHighDb'] as num?)?.toDouble() ?? 0,
        deEsserEnabled: json['deEsserEnabled'] as bool? ?? false,
        deEsserIntensity:
            (json['deEsserIntensity'] as num?)?.toDouble() ?? 0.4,
        expanderEnabled: json['expanderEnabled'] as bool? ?? false,
        expanderThresholdDb:
            (json['expanderThresholdDb'] as num?)?.toDouble() ?? -42,
        expanderRatio: (json['expanderRatio'] as num?)?.toDouble() ?? 1.5,
        compressorEnabled: json['compressorEnabled'] as bool? ?? false,
        compressorThresholdDb:
            (json['compressorThresholdDb'] as num?)?.toDouble() ?? -18,
        compressorRatio: (json['compressorRatio'] as num?)?.toDouble() ?? 3,
        compressorAttackMs:
            (json['compressorAttackMs'] as num?)?.toDouble() ?? 15,
        compressorReleaseMs:
            (json['compressorReleaseMs'] as num?)?.toDouble() ?? 180,
        compressorMakeup:
            (json['compressorMakeup'] as num?)?.toDouble() ?? 1,
        overlayScale: (json['overlayScale'] as num?)?.toDouble() ?? 0.35,
        overlayX: (json['overlayX'] as num?)?.toDouble() ?? 0.5,
        overlayY: (json['overlayY'] as num?)?.toDouble() ?? 0.5,
        overlayOpacity: (json['overlayOpacity'] as num?)?.toDouble() ?? 1,
        fadeIn: (json['fadeIn'] as num?)?.toDouble() ?? 0,
        fadeOut: (json['fadeOut'] as num?)?.toDouble() ?? 0,
      );
}
