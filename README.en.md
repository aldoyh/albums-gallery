# Radio Bahrain 3D Gallery

An interactive Three.js museum-style gallery for Radio Bahrain episodes and playlists.  
The scene combines realistic room materials, track lighting, compact artwork captions, validated per-artwork links, and smooth keyboard/mouse/touch navigation.

## Latest screenshots

### Updated gallery overview

![Radio Bahrain 3D Gallery updated overview](screenshot-202701020420-overview.png)

### Auto-tour (screensaver) angle

![Radio Bahrain 3D Gallery screensaver view](screenshot-202701020420-screensaver.png)

## Highlights

- 53 local artwork panels distributed across all four walls
- Automatic year grouping + year placards in the room
- Tajawal-powered compact labels under each artwork (1–2 lines)
- Click behavior unified across artwork, frame, and label to open the mapped show URL
- Lighting and tone rebalanced to reduce clipping and keep labels visually consistent with wall exposure
- Performance-oriented indoor plant setup (lighter geometry, corner-safe placement)
- Procedural wood floor, wall finish, ceiling treatment, and physically based frame/glass materials
- WASD / arrow movement + mouse/touch look + wheel zoom + reset button
- Optional slow screensaver tour mode
- Loading overlay with progress and ETA

## Run locally

### Quick start

```bash
./build-and-run.sh
```

This validates files, prepares [dist/](/Users/aldoyh/Sites/RADIOBH/albums-gallery/dist), starts a local server, and opens:

```text
http://localhost:8080/3D_Podcasts_Gallery.html
```

### Useful flags

```bash
./build-and-run.sh --port 8081
./build-and-run.sh --no-open
./build-and-run.sh --refresh
./build-and-run.sh --build-only
```

## Controls

| Input | Action |
| --- | --- |
| Mouse drag | Look around |
| Touch drag | Look around (mobile/tablet) |
| `W` / `A` / `S` / `D` | Move |
| Arrow keys | Move |
| Mouse wheel | Zoom in/out |
| Reset View button | Restore initial camera |
| Start/Stop Screensaver | Toggle auto-tour |

## Content refresh pipeline

Use the update script to rebuild thumbnail metadata, validate links, and enrich descriptions/summaries:

```bash
./update.sh
```

Output is consumed from:

- [thumbs/](/Users/aldoyh/Sites/RADIOBH/albums-gallery/thumbs)
- [radio_bahrain_thumbs_manifest.json](/Users/aldoyh/Sites/RADIOBH/albums-gallery/radio_bahrain_thumbs_manifest.json)

Requirements for the refresh script:

- `yt-dlp`
- `jq`

## Core project files

- [3D_Podcasts_Gallery.html](/Users/aldoyh/Sites/RADIOBH/albums-gallery/3D_Podcasts_Gallery.html): scene, rendering, UI, input handling
- [build-and-run.sh](/Users/aldoyh/Sites/RADIOBH/albums-gallery/build-and-run.sh): validation/build/run helper
- [update.sh](/Users/aldoyh/Sites/RADIOBH/albums-gallery/update.sh): metadata + thumbnail refresh
- [radio_bahrain_thumbs_manifest.json](/Users/aldoyh/Sites/RADIOBH/albums-gallery/radio_bahrain_thumbs_manifest.json): artwork metadata + links + summaries

## Browser requirements

- A modern browser with WebGL enabled
- Hardware acceleration recommended
- Internet access for CDN-hosted Three.js and Tailwind assets

## Deployment

GitHub Actions workflow: [.github/workflows/deploy-here-now.yml](/Users/aldoyh/Sites/RADIOBH/albums-gallery/.github/workflows/deploy-here-now.yml)