import 'package:flutter_test/flutter_test.dart';
import 'package:cut_club/models/project.dart';
import 'package:cut_club/models/timeline_clip.dart';

void main() {
  test('project round-trips video, image overlay and audio processing settings', () {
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
        '/home/test/voice.wav',
      ],
      clips: [
        TimelineClip(
          id: 'clip-1',
          mediaPath: '/home/test/deadpool.mp4',
          track: 0,
          start: 0,
          duration: 7.0,
          effect: 'warm',
          intensity: 0.8,
          fadeIn: 0.5,
        ),
        TimelineClip(
          id: 'image-1',
          mediaPath: '/home/test/logo.png',
          track: 2,
          start: 1.5,
          duration: 4.0,
          overlayScale: 0.42,
          overlayX: 0.8,
          overlayY: 0.15,
          overlayOpacity: 0.75,
        ),
        TimelineClip(
          id: 'video-overlay-1',
          mediaPath: '/home/test/picture_in_picture.mp4',
          track: 2,
          start: 2.0,
          duration: 3.0,
          overlayScale: 0.5,
        ),
        TimelineClip(
          id: 'voice-1',
          mediaPath: '/home/test/voice.wav',
          track: 1,
          start: 0,
          duration: 7,
          eqEnabled: true,
          eqLowDb: -2,
          eqMidDb: 2,
          eqHighDb: 3,
          deEsserEnabled: true,
          deEsserIntensity: 0.6,
          expanderEnabled: true,
          expanderThresholdDb: -48,
          expanderRatio: 1.8,
          compressorEnabled: true,
          compressorThresholdDb: -20,
          compressorRatio: 3.5,
          compressorAttackMs: 12,
          compressorReleaseMs: 150,
          compressorMakeup: 1.5,
        ),
      ],
    );

    final restored = CutProject.fromJson(project.toJson());
    expect(restored.name, 'Deadpool edit');
    expect(restored.mediaPaths, [
      '/home/test/deadpool.mp4',
      '/home/test/logo.png',
      '/home/test/voice.wav',
    ]);
    expect(restored.clips, hasLength(4));

    final video = restored.clips[0];
    expect(video.isVideo, isTrue);
    expect(video.fadeIn, 0.5);
    expect(video.effect, 'warm');

    final overlay = restored.clips[1];
    expect(overlay.isImage, isTrue);
    expect(overlay.isVideoOverlay, isTrue);
    expect(overlay.isVideo, isFalse);
    expect(overlay.overlayScale, 0.42);
    expect(overlay.overlayX, 0.8);
    expect(overlay.overlayY, 0.15);
    expect(overlay.overlayOpacity, 0.75);

    final videoOverlay = restored.clips[2];
    expect(videoOverlay.isVideoOverlay, isTrue);
    expect(videoOverlay.isImage, isFalse);
    expect(videoOverlay.isVideo, isFalse);
    expect(videoOverlay.duration, 3.0);

    final audio = restored.clips[3];
    expect(audio.isAudio, isTrue);
    expect(audio.eqEnabled, isTrue);
    expect(audio.eqLowDb, -2);
    expect(audio.deEsserEnabled, isTrue);
    expect(audio.deEsserIntensity, 0.6);
    expect(audio.expanderEnabled, isTrue);
    expect(audio.expanderRatio, 1.8);
    expect(audio.compressorEnabled, isTrue);
    expect(audio.compressorRatio, 3.5);
  });

  test('media file types and timeline roles are classified correctly', () {
    final image = TimelineClip(
      id: 'image',
      mediaPath: '/home/test/still.JPG',
      track: 0,
      start: 0,
    );
    final overlay = TimelineClip(
      id: 'overlay',
      mediaPath: '/home/test/brand.png',
      track: 2,
      start: 1,
    );
    final videoOverlay = TimelineClip(
      id: 'video-overlay',
      mediaPath: '/home/test/broll.webm',
      track: 2,
      start: 1,
    );
    final audio = TimelineClip(
      id: 'audio',
      mediaPath: '/home/test/music.wav',
      track: 1,
      start: 0,
    );

    expect(image.isImage, isTrue);
    expect(image.isVideo, isTrue);
    expect(image.isAudio, isFalse);
    expect(overlay.isImage, isTrue);
    expect(overlay.isVideoOverlay, isTrue);
    expect(overlay.isVideo, isFalse);
    expect(overlay.isAudio, isFalse);
    expect(videoOverlay.isVideoOverlay, isTrue);
    expect(videoOverlay.isImage, isFalse);
    expect(videoOverlay.isVideo, isFalse);
    expect(audio.isImage, isFalse);
    expect(audio.isAudio, isTrue);
    expect(TimelineClip.supportedMediaExtensions, contains('png'));
    expect(TimelineClip.supportedMediaExtensions, contains('mp4'));
  });
}
