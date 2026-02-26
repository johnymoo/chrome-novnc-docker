# Project Structure

```
chrome-novnc-docker/
├── Dockerfile              # Main Docker image definition
├── docker-compose.yml      # Docker Compose configuration
├── README.md               # Project documentation
├── LICENSE                 # MIT License
├── Makefile                # Build automation (optional)
├── scripts/
│   ├── start.sh           # Main startup script
│   └── entrypoint.sh      # Container entrypoint
├── config/
│   └── supervisord.conf   # Optional: Supervisor config
├── examples/
│   ├── playwright/        # Playwright automation examples
│   ├── selenium/          # Selenium automation examples
│   └── puppeteer/         # Puppeteer automation examples
└── docs/
    └── screenshot-novnc.png  # Documentation images
```

## Key Files

### Dockerfile
- Based on Ubuntu 22.04
- Installs Xvfb, Chrome, noVNC, VNC server
- Creates non-root `chrome` user
- Exposes ports 8080 (noVNC), 5900 (VNC), 9222 (DevTools)

### docker-compose.yml
- Simplified deployment
- Volume mounts for downloads
- Environment variables for configuration
- Resource limits (optional)

### scripts/start.sh
- Orchestrates service startup:
  1. Xvfb (virtual display)
  2. Fluxbox (window manager)
  3. Chrome (browser)
  4. x11vnc (VNC server)
  5. noVNC (web VNC)
- Handles signals and cleanup

## Build Process

```bash
# Build image
docker build -t chrome-novnc .

# Run container
docker run -d -p 8080:8080 -p 9222:9222 chrome-novnc

# Or use docker-compose
docker-compose up -d
```
