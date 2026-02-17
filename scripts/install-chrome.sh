#!/usr/bin/env bash
# Install Google Chrome + dependencies for headless browsing on WSL/Linux
set -euo pipefail

echo "==> Installing Chrome dependencies..."
sudo apt-get update -qq
sudo apt-get install -y -qq \
  libnspr4 libnss3 libatk1.0-0 libatk-bridge2.0-0 \
  libcups2 libdrm2 libxkbcommon0 libxcomposite1 \
  libxdamage1 libxrandr2 libgbm1 libpango-1.0-0 \
  libasound2t64 fonts-liberation xdg-utils 2>/dev/null || \
sudo apt-get install -y -qq \
  libnspr4 libnss3 libatk1.0-0 libatk-bridge2.0-0 \
  libcups2 libdrm2 libxkbcommon0 libxcomposite1 \
  libxdamage1 libxrandr2 libgbm1 libpango-1.0-0 \
  libasound2 fonts-liberation xdg-utils 2>/dev/null

echo "==> Downloading Google Chrome..."
wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -O /tmp/google-chrome.deb

echo "==> Installing Google Chrome..."
sudo dpkg -i /tmp/google-chrome.deb 2>/dev/null || sudo apt-get --fix-broken install -y -qq
rm -f /tmp/google-chrome.deb

echo "==> Verifying installation..."
CHROME_VERSION=$(google-chrome-stable --version 2>/dev/null || echo "NOT FOUND")
echo "Chrome: $CHROME_VERSION"

if command -v google-chrome-stable &>/dev/null; then
  echo "==> Testing headless mode..."
  google-chrome-stable --headless --no-sandbox --disable-gpu \
    --remote-debugging-port=19999 --user-data-dir=/tmp/chrome-test-$$ \
    about:blank &
  CHROME_PID=$!
  sleep 2
  if curl -sf http://127.0.0.1:19999/json/version > /dev/null 2>&1; then
    echo "==> Headless Chrome CDP is working!"
  else
    echo "==> WARNING: CDP not responding. Chrome may need additional dependencies."
  fi
  kill $CHROME_PID 2>/dev/null || true
  rm -rf /tmp/chrome-test-$$
  echo ""
  echo "==> Done! Chrome is ready for OpenClaw."
  echo "    Path: $(which google-chrome-stable)"
else
  echo "==> ERROR: Chrome installation failed."
  exit 1
fi
