# Cut Club

A Linux-first, local-first Flutter video editor.

## Functional foundation

- Modular project structure: models, services, screens, and widgets.
- Local project metadata and timeline persistence.
- Import local video and audio into the project bin.
- Drag media from the bin onto video or audio timeline tracks.
- Move and resize clips, select and remove clips.
- Preview selected video with play/pause and seeking.
- Per-clip color preview presets: original, monochrome, warm, cool, vivid.

## Linux dependencies

Cut Club uses media_kit for desktop playback. On Debian/Ubuntu install MPV:

    sudo apt install libmpv-dev mpv

Then run:

    flutter pub get
    flutter run -d linux

Timeline clips currently start at five seconds and can be resized. Effects are preview-only: rendered export, audio mixing, waveform generation, frame-accurate trimming, and Cut Club AI are not implemented yet.

## License

GNU General Public License, version 2 (GPL-2.0), see LICENSE.
