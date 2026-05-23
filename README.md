# Video Compression Script

Batch compress `.mov` and `.mp4` files using FFmpeg's HEVC (H.265) encoder. Only targets files above a configurable bitrate threshold, skips the rest.
The script scans the current directory and all subfolders (one level deep) for `.mov` and `.mp4` files. (Designed for iphone photos archive structure on PC)

## Requirements

- [FFmpeg](https://ffmpeg.org/download.html) (with libx265 support)
- Bash shell (Linux, macOS, Git Bash on Windows, or WSL)

<details>
<summary>How to install FFmpeg</summary>

**Conda:**
```bash
conda install -c conda-forge ffmpeg
```

**macOS (Homebrew):**
```bash
brew install ffmpeg
```

**Ubuntu/Debian:**
```bash
sudo apt update && sudo apt install ffmpeg
```

**Windows (manual):**
1. Download a full build from [gyan.dev](https://www.gyan.dev/ffmpeg/builds/) (includes libx265)
2. Extract and add the `bin/` folder to your system PATH

> FFmpeg may already be installed if you have Git Bash, OBS Studio, Handbrake, or Anaconda. Run `where ffmpeg` to check.

**Verify installation (all platforms):**
```bash
ffmpeg -version
ffprobe -version
```

</details>


## Usage

1. Place the script in the root folder containing your video files (or subfolders of videos).
2. Run:

**Linux/macOS:**
```bash
chmod +x compress.sh
./compress.sh
```

**Git Bash / WSL (Windows):**
```bash
bash compress.sh
```

## What It Does

1. Probes each video file's bitrate using `ffprobe`
2. Skips files at or below the bitrate threshold (default: 5 Mbps)
3. Re-encodes qualifying files with HEVC at the configured CRF value
4. Copies the audio stream without re-encoding
5. Moves the original file to an `./originals/` folder
6. Renames the compressed file to the original filename

If encoding fails, the original file is left untouched.

## Configuration

Edit the variables at the top of the script:

| Variable | Default | Description |
|---|---|---|
| `ROOT_DIR` | `.` | Root folder to scan |
| `ORIGINALS_DIR` | `./originals` | Where originals are moved after compression |
| `CRF` | `22` | Quality level (lower = higher quality, larger file) |
| `PRESET` | `slow` | Encoding speed/efficiency tradeoff |
| `BITRATE_THRESHOLD` | `5000000` | Minimum bitrate (bps) to trigger compression |

### CRF Guidelines

| CRF | Quality | Use Case |
|---|---|---|
| 18-20 | Visually lossless | Archival, professional footage |
| 22-24 | High quality | Personal videos you want to keep long term |
| 28 | Good quality | General storage savings |
| 32+ | Noticeable degradation | Maximum compression |

## Windows Support

The bash version works as-is in Git Bash or WSL. 

## Notes

- Files already inside the `originals` folder are automatically skipped.
- The audio stream is copied directly (no re-encoding) since re-encoding lossy AAC to a lossless codec provides no benefit.
- iPhone videos are typically recorded at high bitrates for real-time capture speed. Re-encoding with `preset slow` achieves significantly better compression without meaningful quality loss.
- To preview quality before batch processing, encode a short sample:

```bash
ffmpeg -i input.MOV -ss 00:01:00 -t 10 -c:v libx265 -crf 22 -preset slow -c:a copy sample.mov
```

## Acknowledgements

This project was generated with the assistance of [Claude](https://claude.ai) by Anthropic.
