# Chrome + Xvfb + noVNC Docker

A complete Docker solution for running Google Chrome with virtual display (Xvfb) and noVNC web interface on Ubuntu Server (headless).

## Features

- ✅ **Google Chrome** - Full browser with GUI support via Xvfb
- ✅ **Xvfb (X Virtual Framebuffer)** - Virtual display server, no physical GPU needed
- ✅ **noVNC** - Web-based VNC client, access browser from any device
- ✅ **Playwright/Selenium Ready** - Pre-configured for browser automation
- ✅ **Chrome DevTools Protocol** - Remote debugging on port 9222
- ✅ **Lightweight** - Runs on any Ubuntu Server without GUI

## Quick Start

### Using Docker Compose (Recommended)

```bash
# Clone this repository
git clone https://github.com/yourusername/chrome-novnc-docker.git
cd chrome-novnc-docker

# Start the container
docker-compose up -d

# Access noVNC
open http://localhost:8080/vnc.html
```

### Using Docker Run

```bash
docker run -d \
  --name chrome-novnc \
  -p 8080:8080 \
  -p 5900:5900 \
  -p 9222:9222 \
  ghcr.io/yourusername/chrome-novnc:latest
```

## Ports

| Port | Service | Description |
|------|---------|-------------|
| 8080 | noVNC | Web-based VNC access |
| 5900 | VNC | Native VNC client access |
| 9222 | Chrome DevTools | Remote debugging protocol |

## Usage

### 1. Web Access (noVNC)

Open your browser and navigate to:
```
http://your-server-ip:8080/vnc.html
```

Click **Connect** to access the Chrome browser.

### 2. Automation with Playwright

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    # Connect to remote Chrome
    browser = p.chromium.connect_over_cdp("http://your-server-ip:9222")
    context = browser.new_context()
    page = context.new_page()
    
    page.goto("https://example.com")
    page.screenshot(path="screenshot.png")
    
    context.close()
    browser.close()
```

### 3. Automation with Selenium

```python
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.chrome.service import Service

chrome_options = Options()
chrome_options.add_experimental_option("debuggerAddress", "your-server-ip:9222")

driver = webdriver.Chrome(options=chrome_options)
driver.get("https://example.com")
print(driver.title)
driver.quit()
```

### 4. Native VNC Client

Connect with any VNC client:
```
Server: your-server-ip:5900
Password: (no password by default)
```

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SCREEN_WIDTH` | 1920 | Virtual screen width |
| `SCREEN_HEIGHT` | 1080 | Virtual screen height |
| `SCREEN_DEPTH` | 24 | Color depth (bits) |
| `CHROME_ARGS` | - | Additional Chrome flags |
| `VNC_PASSWORD` | - | Set VNC password (optional) |

### Docker Compose Example with Custom Config

```yaml
version: '3.8'

services:
  chrome-novnc:
    build: .
    ports:
      - "8080:8080"
      - "5900:5900"
      - "9222:9222"
    environment:
      - SCREEN_WIDTH=2560
      - SCREEN_HEIGHT=1440
      - VNC_PASSWORD=your_secure_password
    volumes:
      - ./downloads:/home/chrome/downloads
    restart: unless-stopped
```

## Building from Source

```bash
# Build the image
docker build -t chrome-novnc .

# Run locally
docker run -d -p 8080:8080 -p 5900:5900 -p 9222:9222 chrome-novnc
```

## Architecture

```
┌─────────────────┐     ┌──────────────┐     ┌──────────────┐
│   User Browser  │────▶│   noVNC      │────▶│  VNC Server  │
│   (any device)  │◀────│   (Web)      │◀────│  (x11vnc)    │
└─────────────────┘     └──────────────┘     └──────────────┘
                                                      │
                                               ┌──────┴──────┐
                                               ▼             ▼
                                        ┌─────────┐    ┌──────────┐
                                        │  Xvfb   │    │  Chrome  │
                                        │ (Virtual)│    │ (Browser)│
                                        └─────────┘    └──────────┘
```

## Screenshots

![noVNC Interface](docs/screenshot-novnc.png)
*noVNC web interface accessing Chrome browser*

## Use Cases

- 🧪 **Web Scraping** - Run headless or visual scraping bots
- 🤖 **RPA** - Robotic Process Automation with visual feedback
- 🧑‍💻 **Remote Development** - Browser-based IDE access
- 🎥 **Session Recording** - Record user interactions for testing
- 🔒 **Secure Browsing** - Isolate browsing sessions in containers

## Troubleshooting

### Chrome crashes on startup

Add these flags to Chrome:
```bash
--no-sandbox --disable-dev-shm-usage --disable-gpu
```

### Chinese characters display as squares

Install Chinese fonts:
```dockerfile
RUN apt-get install -y fonts-wqy-microhei fonts-noto-cjk
```

### High memory usage

Reduce screen resolution:
```yaml
environment:
  - SCREEN_WIDTH=1280
  - SCREEN_HEIGHT=720
```

### VNC connection refused

Check if Xvfb started correctly:
```bash
docker logs chrome-novnc
```

## Security Considerations

⚠️ **Default configuration has no authentication!**

For production use:
1. Set `VNC_PASSWORD` environment variable
2. Use reverse proxy (nginx/traefik) with HTTPS
3. Restrict port access with firewall
4. Run behind VPN for sensitive applications

## License

MIT License - See [LICENSE](LICENSE) for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Acknowledgments

- [noVNC](https://github.com/novnc/noVNC) - HTML5 VNC client
- [Xvfb](https://www.x.org/releases/X11R7.6/doc/man/man1/Xvfb.1.xhtml) - Virtual framebuffer X server
- [x11vnc](https://github.com/LibVNC/x11vnc) - VNC server for real X displays
