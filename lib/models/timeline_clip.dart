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

  bool get isAudio {
    final extension = mediaPath.split('.').last.toLowerCase();
    return track == 1 || audioExtensions.contains(extension);
  }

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
