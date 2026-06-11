# Delphi-FFMPEG

Pascal bindings for **FFmpeg 8.1.1** shared libraries (Windows).

## Requirements

- Delphi 10.3 Rio or newer (verified on **Delphi 13 Florence**)
- Free Pascal 3.0.4+ (optional)
- FFmpeg **8.1.1** shared DLLs for Windows (see below)

## Repository layout

| Path | Description |
|------|-------------|
| `source/` | Pascal units: `libavcodec`, `libavformat`, `libavutil`, … |
| `examples/` | Official FFmpeg API samples; open `examples/Examples.groupproj` |
| `sdl/` | JEDI-SDL bindings (used by `ffmpeg_sample_player`) |
| `bin/` | Build output, DLL download script |

## Build examples

### Delphi IDE

1. Open `examples/Examples.groupproj` in Delphi.
2. Build All — search paths to `source/` (and `sdl/` for the player) are set in each `.dproj`.
3. Place FFmpeg DLLs next to the built `.exe` or add their folder to `PATH`.

### Command line (Win64)

```powershell
cd examples
.\build_all.ps1
```

The script compiles all examples with `dcc64` and writes `.exe` files to `bin/`.

Download runtime DLLs:

```powershell
cd bin
.\download_ffmpeg_dll.ps1
```

## FFmpeg 8.1.1 DLLs (runtime)

Bindings expect these library names (from `source/ffmpeg.inc`):

- `avcodec-62.dll`, `avformat-62.dll`, `avutil-60.dll`
- `avdevice-62.dll`, `avfilter-11.dll`, `postproc-58.dll`
- `swresample-6.dll`, `swscale-9.dll`

Download a **FFmpeg 8.1.x shared** build for Windows (e.g. from [BtbN/FFmpeg-Builds releases](https://github.com/BtbN/FFmpeg-Builds/releases) — pick an 8.1.x shared build).

Copy the DLLs into your output folder (`bin/` or `examples/Win64/Debug/` etc.) or into a directory on `PATH`.

## Integration with Delphi-OpenCV

[Delphi-OpenCV](https://github.com/Laex/Delphi-OpenCV) uses this project via the embedded copy at `Delphi-OpenCV/Delphi-FFMPEG/` and the runtime package `rtpFFMPEG`. Keep both copies of `source/` in sync when updating bindings.

Install order in OpenCV: `rtpFFMPEG` → `rclVCLOpenCV` → …

OpenCV samples using FFmpeg: `samples/Components/cFFmpegIPCamSource`, `samples/MultiDemo/IPCamVideoCapture`.

## Notes

- Many legacy API symbols are marked deprecated in FFmpeg 8.x — compiler warnings W1000 are expected.
- `ffmpeg_sample_player` requires `SDL.dll` (SDL 1.2) in addition to FFmpeg DLLs.
- Examples use the modern `codecpar` / `avcodec_send_packet` / `avcodec_receive_frame` API where applicable.
