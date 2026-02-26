#!/bin/bash
# Entrypoint script - performs setup before starting services

set -e

echo "Chrome + Xvfb + noVNC Container"
echo "================================"

# Ensure required directories exist
mkdir -p /home/chrome/downloads
mkdir -p /home/chrome/.config/google-chrome
mkdir -p /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

# Set proper ownership
sudo chown -R chrome:chrome /home/chrome || true

# Check if running as chrome user
if [ "$(id -u)" != "$(id -u chrome)" ]; then
    echo "Switching to chrome user..."
    exec sudo -u chrome "$@"
else
    exec "$@"
fi
