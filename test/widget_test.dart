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
      mediaPaths: ['/home/test/deadpool.mp4'],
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
      ],
    );

    final restored = CutProject.fromJson(project.toJson());
    expect(restored.name, 'Deadpool edit');
    expect(restored.mediaPaths, ['/home/test/deadpool.mp4']);
    expect(restored.clips, hasLength(1));
    expect(restored.clips.single.start, 2.5);
    expect(restored.clips.single.duration, 7.0);
    expect(restored.clips.single.effect, 'warm');
    expect(restored.clips.single.intensity, 0.8);
  });
}
