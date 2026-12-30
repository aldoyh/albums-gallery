# Radio Bahrain 3D Gallery

An interactive Three.js gallery that presents Radio Bahrain podcast and playlist artwork as a virtual museum. The experience includes a fully textured room, suspended track lighting, framed artwork on all four walls, and mouse, touch, keyboard, and scroll controls.

## Screenshots

### Gallery overview

![Radio Bahrain 3D Gallery overview](screenshot-20261230235549.png)

### Walk-through view

![Radio Bahrain 3D Gallery alternate view](screenshot-20261230235622.png)

## Features

- 53 local podcast and playlist thumbnails displayed across two rows on four walls
- Procedurally generated hardwood floor, plaster walls, and ceiling textures
- Soft ambient and spotlight lighting with Three.js shadow rendering
- Solid-oak bench and a subtle Radio Bahrain logo on the floor
- Drag-to-look mouse and touch controls
- WASD and arrow-key walking with camera bounds
- Scroll-wheel zoom and a one-click reset control
- Loading and fallback artwork states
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

Clicking the gallery opens the [Radio Bahrain YouTube channel](https://www.youtube.com/@Radio-Bahrain) in a new tab.

## Project Files

```text
.
├── 3D_Podcasts_Gallery.html       # Gallery scene, UI, and interaction logic
├── radio-bh-logo-round-corners.png
├── radio_bahrain_thumbs.json       # Exported YouTube thumbnail URLs
├── update_thumbs.sh                # Refreshes the thumbnail URL data
├── thumbs/                         # 53 local gallery images (0.jpg–52.jpg)
├── screenshot-20261230235549.png
└── screenshot-20261230235622.png
```

## Refresh Thumbnail Data

The included shell script retrieves playlist and video thumbnail metadata for the Radio Bahrain YouTube channel.

```bash
./update_thumbs.sh
```

This script requires:

- `yt-dlp`
- `jq`

The gallery itself uses the downloaded files from `thumbs/`, not `radio_bahrain_thumbs.json` directly.

## Browser Compatibility

The experience uses WebGL and standard modern browser APIs. For best results, use a current version of Chrome, Edge, Firefox, or Safari and enable hardware acceleration.

## Privacy

The page loads:

- Three.js from cdnjs
- Tailwind CSS from the Tailwind CDN
- Artwork and logo assets from the local `thumbs/` and project directories

An empty local asset or unavailable CDN will affect the corresponding visual component.