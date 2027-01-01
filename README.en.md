# Radio Bahrain 3D Gallery

An interactive Three.js gallery that presents Radio Bahrain podcast and playlist artwork as a virtual museum. The experience includes a fully textured room, suspended track lighting, framed artwork on all four walls, and mouse, touch, keyboard, and scroll controls.

## Screenshots

### Gallery overview

![Radio Bahrain 3D Gallery overview](screenshot-20261230235549.png)

### Walk-through view

![Radio Bahrain 3D Gallery alternate view](screenshot-20261230235622.png)

### Realism refresh (indoor plants + tiny captions)

![Radio Bahrain 3D Gallery realism refresh](screenshot-20270101124600.png)

## Features

- 53 local podcast and playlist thumbnails displayed across two rows on four walls
- Artwork automatically grouped by release year in the gallery layout
- Procedurally generated hardwood floor, plaster walls, and ceiling textures
- Improved physically based materials for frames, artwork glass, floor varnish, and wall finishes
- Enhanced room realism with refined light balance, color output, and shadow tuning
- Realistic indoor plants (areca + snake-plant style) with textured leaves and soft shadows
- Solid-oak bench and a subtle Radio Bahrain logo on the floor
- Tiny Tajawal labels under each artwork with playlist summary text
- Per-artwork links validated and opened directly from the artwork/caption/frame click target
- Drag-to-look mouse and touch controls
- WASD and arrow-key walking with camera bounds
- Scroll-wheel zoom and a one-click reset control
- Loading overlay with progress bar and ETA, plus fallback artwork states
- Responsive canvas and HiDPI rendering

## Requirements

- A modern browser with WebGL enabled
- A local web server
- Internet access for the Tailwind CSS and Three.js CDN assets

No package installation or build step is required.

## Run Locally

From the project directory, start any local static server. For example:

```bash
python3 -m http.server 8080
```

Then open:

```text
http://localhost:8080/3D_Podcasts_Gallery.html
```

## Controls

| Input | Action |
| --- | --- |
| Mouse drag | Look around |
| `W` / Arrow Up | Move forward |
| `S` / Arrow Down | Move backward |
| `A` / Arrow Left | Move left |
| `D` / Arrow Right | Move right |
| Mouse wheel | Adjust zoom |
| Touch drag | Look around on touch devices |
| Reset View | Restore the starting camera position |
| Start/Stop Screensaver | Toggle an infinite slow auto-tour around the gallery |

Clicking any artwork opens its designated show (video/playlist) in a new tab. Clicking empty space falls back to the [Radio Bahrain YouTube channel](https://www.youtube.com/@Radio-Bahrain).

## Project Files

```text
.
├── 3D_Podcasts_Gallery.html       # Gallery scene, UI, and interaction logic
├── radio-bh-logo-round-corners.png
├── radio_bahrain_thumbs.json       # Exported YouTube thumbnail URLs
├── radio_bahrain_thumbs_manifest.json # Thumbnail metadata (file, title, year, showUrl, description, summary)
├── update.sh                       # Refreshes thumbnails + validates links + builds summaries
├── thumbs/                         # 53 local gallery images (0.jpg–52.jpg)
├── screenshot-20261230235549.png
└── screenshot-20261230235622.png
```

## Refresh Thumbnail Data

The included shell script retrieves playlist/video thumbnail metadata, validates playlist links, generates concise descriptions/summaries, and updates local files in `thumbs/` while showing progress and ETA.

```bash
./update.sh
```

This script requires:

- `yt-dlp`
- `jq`

The gallery uses local files from `thumbs/` and year metadata from `radio_bahrain_thumbs_manifest.json`.

## Browser Compatibility

The experience uses WebGL and standard modern browser APIs. For best results, use a current version of Chrome, Edge, Firefox, or Safari and enable hardware acceleration.

## Automated here.now Deployment

This repository includes a GitHub Actions workflow at [.github/workflows/deploy-here-now.yml](/Users/aldoyh/Sites/RADIOBH/albums-gallery/.github/workflows/deploy-here-now.yml) that publishes the gallery to `gallery.radiobh.here.now` on pushes to `main` (and also supports manual runs).

Required GitHub settings:

- Repository secret: `HERENOW_API_KEY`
- Repository variable: `HERENOW_SLUG` (optional; defaults to `frosty-island-wss6`)
- Repository variable: `HERENOW_WORKSPACE` (optional; defaults to `radiobh`)

## Privacy

The page loads:

- Three.js from cdnjs
- Tailwind CSS from the Tailwind CDN
- Artwork and logo assets from the local `thumbs/` and project directories

An empty local asset or unavailable CDN will affect the corresponding visual component.