import 'package:flutter_test/flutter_test.dart';
import 'package:cut_club/models/project.dart';
import 'package:cut_club/models/timeline_clip.dart';

void main() {
  test('project round-trips timeline clips through JSON', () {
    final now = DateTime.utc(2026, 12, 11);
    final project = CutProject(
      id: 'project-1',
      name: 'Deadpool edit',
      format: 'YouTube · 16:9',
      createdAt: now,
      updatedAt: now,
      mediaPaths: [
        '/home/test/deadpool.mp4',
        '/home/test/logo.png',
      ],
      clips: [
        TimelineClip(
          id: 'clip-1',
          mediaPath: '/home/test/deadpool.mp4',
          track: 0,
          start: 2.5,
          duration: 7.0,
          effect: 'warm',
          intensity: 0.8,
        ),
        TimelineClip(
          id: 'image-1',
          mediaPath: '/home/test/logo.png',
          track: 0,
          start: 9.5,
          duration: 4.0,
        ),
      ],
    );

    final restored = CutProject.fromJson(project.toJson());
    expect(restored.name, 'Deadpool edit');
    expect(restored.mediaPaths, [
      '/home/test/deadpool.mp4',
      '/home/test/logo.png',
    ]);
    expect(restored.clips, hasLength(2));
    expect(restored.clips.first.start, 2.5);
    expect(restored.clips.first.duration, 7.0);
    expect(restored.clips.first.effect, 'warm');
    expect(restored.clips.first.intensity, 0.8);
    expect(restored.clips.last.isImage, isTrue);
    expect(restored.clips.last.isAudio, isFalse);
    expect(restored.clips.last.duration, 4.0);
  });

  test('image and audio file types are classified correctly', () {
    final image = TimelineClip(
      id: 'image',
      mediaPath: '/home/test/still.JPG',
      track: 0,
      start: 0,
    );
    final audio = TimelineClip(
      id: 'audio',
      mediaPath: '/home/test/music.wav',
      track: 1,
      start: 0,
    );

    expect(image.isImage, isTrue);
    expect(image.isAudio, isFalse);
    expect(audio.isImage, isFalse);
    expect(audio.isAudio, isTrue);
    expect(TimelineClip.supportedMediaExtensions, contains('png'));
    expect(TimelineClip.supportedMediaExtensions, contains('mp4'));
  });
}
