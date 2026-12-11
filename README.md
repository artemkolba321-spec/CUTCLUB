# Cut Club

**A Linux-first, local-first video editor built around an AI-assisted editing workflow.**

Cut Club is a personal video-editing studio designed for creators who want a capable desktop editor on Linux without giving up creative control. The long-term goal is to combine a practical timeline editor with a local AI assistant that can understand editing instructions and operate the editing engine.

## Product direction

- **Project Hub** — recent projects, new projects, and ideas for the next video.
- **Editing workspace** — media bin, effects, audio tools, preview, and a multi-track timeline.
- **AI editing assistant** — describe an edit in natural language; the assistant turns the request into an editable sequence of timeline operations.
- **Local-first workflow** — keep source footage and AI processing on the user's machine wherever possible.
- **Keyboard-driven editing** — fast shortcuts for navigation, speed changes, and effect workflows.

## Platform and technology

- Flutter desktop UI, with Linux as the primary development and release target.
- FFmpeg is the planned media-processing foundation.
- Local AI components are planned for transcription, footage analysis, and editing assistance.

The implementation is being developed incrementally. The current build is the first Project Hub UI prototype; editing, media processing, and AI features are not implemented yet.

## Getting started

Install the Flutter SDK and the Linux desktop development dependencies, then run:

```bash
flutter doctor -v
flutter pub get
flutter run -d linux
```

To analyze the project:

```bash
flutter analyze
flutter test
```

## License

Cut Club is distributed under the GNU General Public License, version 2 (GPL-2.0), as provided in the `LICENSE` file.
