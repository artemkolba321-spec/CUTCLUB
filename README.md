# Cut Club

**A Linux-first, local-first video editor built around an AI-assisted editing workflow.**

Cut Club is a personal video-editing studio designed for creators who want a capable desktop editor on Linux without giving up creative control. The long-term goal is to combine a practical timeline editor with a local AI assistant that can understand editing instructions and operate the editing engine.

## Product direction

- **Project Hub** — create, search, rename, delete, and reopen projects.
- **Editing workspace** — media bin, effects, audio tools, preview, and a multi-track timeline.
- **AI editing assistant** — describe an edit in natural language; the assistant turns the request into an editable sequence of timeline operations.
- **Local-first workflow** — keep project metadata, source footage, and AI processing on the user's machine wherever possible.
- **Keyboard-driven editing** — fast shortcuts for navigation, speed changes, and effect workflows.

## Current implementation

The first functional local workflow is now in place:

- Project metadata is saved as JSON in the operating system's application-support directory.
- Projects survive application restarts and can be searched, renamed, deleted, and reopened.
- A project opens an editor workspace.
- Video and audio files can be selected from disk and listed in the project's Bin.
- Imported media is referenced by its original file path; Cut Club does not move, duplicate, or delete source footage.

The preview player, editable multi-track timeline, effects processing, export pipeline, and AI assistant are **not implemented yet**. The current timeline and preview areas are placeholders.

## Platform and technology

- Flutter desktop UI, with Linux as the primary development and release target.
- FFmpeg is the planned media-processing foundation.
- Local AI components are planned for transcription, footage analysis, and editing assistance.
- Local project metadata uses JSON; media remains in its original location.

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
