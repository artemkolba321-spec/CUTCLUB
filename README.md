# Cut Club

A Linux-first, local-first Flutter video editor.

## Current functionality

- Modular project structure and local JSON project persistence.
- Import local video, audio, and still images (PNG, JPG, WEBP, BMP, GIF, TIFF) into the project bin.
- Drag media onto separate VIDEO and AUDIO timeline tracks.
- Move and resize clips, select and remove clips.
- Probe source media duration with FFprobe when adding a clip.
- Preview selected video with play/pause and seeking using media_kit.
- Place still images on the VIDEO track as duration-based clips; preview and MP4 export render them as still frames.
- Filmstrip thumbnail preview on video clips and generated audio waveform images.
- Per-clip color effects: original, monochrome, warm, cool, vivid.
- MP4 export through FFmpeg with H.264/AAC encoding, clip effects, source audio where present, and audio-track mixing.

## Linux dependencies

Install Flutter's Linux build dependencies, MPV, and FFmpeg tools:

    sudo apt update
    sudo apt install -y libmpv-dev mpv ffmpeg

Then run:

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d linux

## Export notes

The export pipeline currently renders video clips in timeline order as a continuous sequence. It mixes available source audio and audio-track clips, applying each audio clip's timeline start as a delay. Timeline gaps, overlapping video compositing, source in/out trim handles, transitions, and exact frame-rate conforming are not implemented yet. FFmpeg and FFprobe must be available on PATH.

Effects are rendered into the exported video. Cut Club AI is not connected yet; the AI tab is a planned workflow rather than a working assistant.

## License

GNU General Public License, version 2 (GPL-2.0), see LICENSE.
