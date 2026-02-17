# 🌐 browser-wsl

**Give your OpenClaw agent autonomous browsing on WSL/Linux.**

No relay extension. No human clicking toolbar icons. No "tab not found" errors. Just headless Chrome controlled directly by your agent via CDP.

## The Problem

OpenClaw's default browser setup uses a Chrome extension relay (`profile=chrome`). On WSL/Linux, this has major issues:

- ❌ **No browser found** — WSL doesn't have a GUI browser by default
- ❌ **Cross-origin navigation breaks** — Chrome reassigns target IDs, relay extension loses track
- ❌ **Requires human at keyboard** — Someone must click the extension icon to attach tabs
- ❌ **"Tab not found" errors** — After any `navigate` call across origins

## The Solution

Install headless Google Chrome directly on WSL and configure a managed `openclaw` browser profile. The gateway controls Chrome via CDP — no extension middleman.

- ✅ Works 24/7, no human needed
- ✅ Cross-origin navigation just works
- ✅ Agent can browse, scrape, research autonomously
- ✅ Runs alongside the relay (use both profiles)

## Quick Start

### 1. Install

```bash
# Clone this skill
git clone https://github.com/bronbot/browser-wsl.git
cd browser-wsl

# Install Chrome + dependencies (requires sudo)
bash scripts/install-chrome.sh
```

### 2. Configure OpenClaw

Add to your `~/.openclaw/openclaw.json`:

```json
{
  "browser": {
    "enabled": true,
    "executablePath": "/usr/bin/google-chrome-stable",
    "headless": true,
    "noSandbox": true,
    "profiles": {
      "openclaw": {
        "cdpPort": 18800,
        "color": "#FF4500"
      }
    }
  }
}
```

Or use the OpenClaw CLI:
```bash
openclaw config set browser.enabled true
openclaw config set browser.executablePath /usr/bin/google-chrome-stable
openclaw config set browser.headless true
openclaw config set browser.noSandbox true
```

### 3. Use

```bash
# Start the managed browser
openclaw browser --browser-profile openclaw start

# Open a page
openclaw browser --browser-profile openclaw open https://example.com

# Take a snapshot
openclaw browser --browser-profile openclaw snapshot
```

Your agent can now use `browser` tool calls with `profile=openclaw` for autonomous browsing.

## Dual Profile Setup (Recommended)

Keep both profiles for maximum flexibility:

| Profile | When | Human Needed |
|---------|------|-------------|
| `chrome` (relay) | Sites with your logins, Cloudflare-protected | Yes |
| `openclaw` (headless) | Research, scraping, public sites | No |

## Requirements

- WSL2 or Linux (Ubuntu 20.04+)
- sudo access (for Chrome installation)
- OpenClaw with browser support enabled

## Limitations

- Cloudflare challenges still block headless Chrome
- Fresh Chrome profile (no cookies from your real browser)
- Headless only — no visible browser window on WSL

## License

MIT
