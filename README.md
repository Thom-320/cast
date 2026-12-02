# Cast — remote presentation control

A self-hosted app to upload presentations (PDF, PPTX or Reveal.js HTML), turn them into web slides, and control them from your phone.

Original project by [matwate](https://github.com/matwate/cast). This is a fork.

## Features

- 📤 Upload PDF or PPTX presentations
- 🔄 Automatic conversion to web slides
- 🎛️ Remote control via mobile device
- 📱 QR code for quick connection
- 🔌 Real-time WebSocket communication
- 📊 Slide state synchronization

## Quick Start with Nix

```bash
# Clone and enter the environment
git clone https://github.com/Thom-320/cast.git
cd cast
nix run .

# With custom WebSocket URL
WEBSOCKET_URL='ws://your-domain/ws/' nix run .
```

## Manual Setup

### Prerequisites

- Gleam (>= 1.3.0)
- Node.js (>= 18)
- poppler-utils (pdftoppm)
- LibreOffice (headless)
- pngquant
- qrrs

### Installation

```bash
# Install dependencies
npm install

# Build static assets
./setup.sh

# Build Gleam application
gleam build
```

### Running

```bash
# Start WebSocket relay (port 8080)
node websocket_relay.js &

# Start Gleam server (port 6767)
gleam run
```

## HTML decks (manim-slides)

Any Reveal.js deck can be uploaded as `.html`; cast adds
`<script src="/assets/cast-remote.js" data-cast-code="...">` before `</body>`
and serves it as is. Assets must be inside the file, so for manim-slides use:

```bash
manim-slides convert --one-file MyScene talk.html
```

Fill in the optional cast code on the upload form to keep the same code across
re-uploads. Phones can join at `/join`.

## Environment Variables

| Variable | Description | Default |
|----------|-------------|----------|
| `WEBSOCKET_URL` | WebSocket server URL | `ws://localhost:8080` |
| `SERVER_HOST` | Server bind address | `0.0.0.0` |
| `SERVER_PORT` | Server port | `6767` |
| `SLIDES_DIR` | Slides output directory | `./slides` |
| `VIEW_DIR` | Presentation HTML directory | `./view` |
| `QR_DIR` | QR code directory | `./qr` |

### Example: Custom WebSocket URL

```bash
export WEBSOCKET_URL='ws://matwa.dev/ws/'
gleam run
```

## Directory Structure

```
cast/
├── src/              # Gleam source code
├── public/            # Static assets
│   └── assets/
│       ├── css/      # Stylesheets
│       ├── js/       # JavaScript files
│       ├── fonts/    # Font files
│       └── vendor/   # Third-party libraries
├── slides/           # Generated slide images
├── view/             # Generated presentation HTML
├── qr/               # Generated QR codes
├── websocket_relay.js # WebSocket relay server
├── setup.sh          # Asset setup script
├── flake.nix         # Nix package definition
└── gleam.toml        # Gleam project config
```

## Architecture

### Components

1. **Gleam Server** (`src/cast.gleam`)
   - HTTP server on port 6767
   - Handles file uploads and conversions
   - Serves static files
   - Manages cast codes via OTP actor

2. **WebSocket Relay** (`websocket_relay.js`)
   - WebSocket server on port 8080
   - Routes messages between presentations and controllers
   - Supports multiple concurrent presentations

3. **Document Processor** (`src/document.gleam`)
   - Converts PDF to PNG using pdftoppm
   - Converts PPTX to PNG using LibreOffice
   - Optimizes PNGs using pngquant
   - Generates presentation HTML with Reveal.js
   - Creates QR codes using qrrs

### WebSocket endpoints

- Controllers: `ws://host:8080/?cast_code={code}&type=controller`
