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
  });

  final String id;
  final String mediaPath;
  int track;
  double start;
  double duration;
  String effect;
  double intensity;
  bool linkedAudio;

  static const audioExtensions = {
    'mp3', 'wav', 'flac', 'ogg', 'm4a', 'aac', 'opus',
  };

  static const imageExtensions = {
    'png', 'jpg', 'jpeg', 'webp', 'bmp', 'gif', 'tif', 'tiff',
  };

  static const videoExtensions = {
    'mp4', 'mov', 'm4v', 'avi', 'mkv', 'webm', 'mpeg', 'mpg',
    '3gp', 'mts', 'm2ts', 'ts', 'wmv', 'flv',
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

  bool get isImage => !isAudio && isImagePath(mediaPath);

  // Track 1 can also hold extracted audio from a video source.
  bool get isAudio => track == 1 || isAudioPath(mediaPath);

  Map<String, dynamic> toJson() => {
        'id': id,
        'mediaPath': mediaPath,
        'track': track,
        'start': start,
        'duration': duration,
        'effect': effect,
        'intensity': intensity,
        'linkedAudio': linkedAudio,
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
      );
}
