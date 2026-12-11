# Cut Club

A Linux-first, local-first Flutter video editor.

## Current functionality

- Modular project structure and local JSON project persistence.
- Import local video, audio, and still images (PNG, JPG, WEBP, BMP, TIFF) into the project bin.
- Drag media onto VIDEO, OVERLAY, and AUDIO timeline tracks; place still images or video clips above the base video as overlays.
- Move and resize clips, select and remove clips.
- Probe source media duration with FFprobe when adding a clip.
- Preview selected video with play/pause and seeking using media_kit, with a Linux screenshot-frame compatibility renderer when external GL textures are not displayed.
- Place still images on the VIDEO track as duration-based clips; preview and MP4 export render them as still frames.
- Filmstrip thumbnail preview on video clips and generated audio waveform images.
- Per-clip color effects: original, monochrome, warm, cool, vivid, plus clip-edge fade in/out transitions.
- Per-overlay size, normalized X/Y position, opacity, and FFmpeg compositing at render time for still images and video overlays.
- Split the selected timeline clip into two equal-duration clips; linked source-audio companions are split with the base video.
- Per-audio-clip EQ, de-esser, expander, and compressor controls rendered through FFmpeg.
- A Project Bin Templates tab with built-in video looks, fades, clean-voice and podcast-voice presets.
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

The export pipeline currently renders video clips in timeline order as a continuous sequence. It mixes available source audio and audio-track clips, applying each audio clip's timeline start as a delay. Timeline gaps, overlapping base-video compositing, source in/out trim handles, cross-dissolve transitions, and exact frame-rate conforming are not implemented yet. The current clip-edge transitions are fade in/out. FFmpeg and FFprobe must be available on PATH.

Effects are rendered into the exported video. The built-in Templates tab is local-only; external template-site ingestion is not connected until a specific source and its reuse/API terms are selected. Cut Club AI is marked **IN DEVELOPMENT**; AI editing is not connected yet.

## License

GNU General Public License, version 2 (GPL-2.0), see LICENSE.
