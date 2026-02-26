FROM ubuntu:22.04

LABEL maintainer="your-email@example.com"
LABEL description="Chrome + Xvfb + noVNC for browser automation"

# Prevent interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:99
ENV SCREEN_WIDTH=1920
ENV SCREEN_HEIGHT=1080
ENV SCREEN_DEPTH=24

# Install dependencies
RUN apt-get update && apt-get install -y \
    # X11 and display
    xvfb \
    x11-utils \
    x11vnc \
    fluxbox \
    # noVNC and websockify
    novnc \
    websockify \
    # Chrome dependencies
    wget \
    curl \
    gnupg \
    ca-certificates \
    fonts-liberation \
    libappindicator3-1 \
    libasound2 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libc6 \
    libcairo2 \
    libcups2 \
    libdbus-1-3 \
    libexpat1 \
    libfontconfig1 \
    libgbm1 \
    libgcc1 \
    libglib2.0-0 \
    libgtk-3-0 \
    libnspr4 \
    libnss3 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libstdc++6 \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxcomposite1 \
    libxcursor1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxi6 \
    libxrandr2 \
    libxrender1 \
    libxss1 \
    libxtst6 \
    lsb-release \
    xdg-utils \
    # Chinese fonts support
    fonts-wqy-microhei \
    fonts-noto-cjk \
    # Utils
    python3 \
    python3-pip \
    net-tools \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Install Google Chrome
RUN wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | apt-key add - \
    && echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list \
    && apt-get update \
    && apt-get install -y google-chrome-stable \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user for Chrome
RUN useradd -m -s /bin/bash chrome \
    && mkdir -p /home/chrome/downloads \
    && chown -R chrome:chrome /home/chrome

# Copy startup scripts
COPY scripts/start.sh /start.sh
COPY scripts/entrypoint.sh /entrypoint.sh
RUN chmod +x /start.sh /entrypoint.sh

# Create necessary directories
RUN mkdir -p /var/log/supervisor /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix

# Expose ports
# 8080 - noVNC web interface
# 5900 - VNC server
# 9222 - Chrome DevTools Protocol
EXPOSE 8080 5900 9222

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8080 || exit 1

# Set working directory
WORKDIR /home/chrome

# Switch to non-root user
USER chrome

# Start services
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/start.sh"]
