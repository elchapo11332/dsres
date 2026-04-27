# SWORD Rewards Telegram Bot

A Telegram bot that watches a Sui mainnet wallet for outgoing **$SWORD**
transfers and posts a "REWARDS CLAIMED" notification (with image) to a
Telegram channel every time a reward is sent.

## Requirements

- **Node.js 20+** (uses built-in `fetch`, `FormData`, `Blob`)
- A Telegram bot token from [@BotFather](https://t.me/BotFather)
- The bot must be added to your channel/group (e.g. **@swordsui**) as an
  **admin** with permission to post messages.
- **Zero npm dependencies.** No `npm install` required.

## Quick start (local)

```bash
TELEGRAM_BOT_TOKEN=123:ABC node index.js
```

## Configuration (env vars)

| Variable | Default | Description |
|---|---|---|
| `TELEGRAM_BOT_TOKEN` | _(required)_ | Bot token from @BotFather |
| `TELEGRAM_CHAT_ID` | `@swordsui` | Channel/group username or numeric chat ID |
| `WATCHED_WALLET` | `0x7576...3f6a` | Sui wallet whose outgoing $SWORD transfers trigger posts |
| `POLL_INTERVAL_MS` | `30000` | How often (ms) to poll Sui RPC |
| `BOT_LINK` | `https://t.me/Swordkombot` | URL used for the "Click & Earn" link |

---

## Deploying for 24/7 operation

This is a long-running background worker (no incoming HTTP), so pick a host
that runs persistent processes — **not** a serverless/autoscale platform.

### Option A — Fly.io (CLI, free trial available)

1. Install flyctl: <https://fly.io/docs/hands-on/install-flyctl/>
2. Sign up + login: `fly auth signup` (or `fly auth login`)
3. From this folder:

   ```bash
   fly launch --no-deploy --copy-config --name sword-rewards-bot
   fly secrets set TELEGRAM_BOT_TOKEN=123:ABC
   fly deploy
   ```

The included `Dockerfile` and `fly.toml` are already set up for a background
worker (no public HTTP).

### Option B — Railway (zip-friendly, GUI)

1. Create an account at <https://railway.app>
2. **New Project → Deploy from GitHub repo** (or use `railway up` CLI from
   this folder).
3. In the service Variables tab, add `TELEGRAM_BOT_TOKEN`.
4. Railway auto-detects Node.js and runs `npm start`.

> Railway's web UI is GitHub-based; for a true zip upload, use the CLI:
> `npm i -g @railway/cli && railway login && railway init && railway up`

### Option C — Render (background worker)

1. <https://render.com> → **New → Background Worker**
2. Connect a GitHub repo (push this folder to one) **or** use Render's CLI.
3. Build command: leave empty (no install needed)
4. Start command: `node index.js`
5. Add env var: `TELEGRAM_BOT_TOKEN`

### Option D — Any VPS (cheapest, full control)

Hetzner / DigitalOcean / Vultr / Contabo — small instance is enough.

```bash
# on the server, after copying the folder over
sudo apt install nodejs npm
npm i -g pm2
TELEGRAM_BOT_TOKEN=123:ABC pm2 start index.js --name sword-rewards-bot
pm2 save && pm2 startup
```

### Option E — Glitch (true zip upload, free)

1. <https://glitch.com> → **New Project → Import from GitHub** or zip.
2. In `.env` set `TELEGRAM_BOT_TOKEN`.
3. Note: Free Glitch projects sleep after 5 minutes idle. Boost the project
   ($8/mo) or "ping" it externally to keep it awake.

### Option F — Docker on anything

```bash
docker build -t sword-rewards-bot .
docker run -d --restart=always \
  -e TELEGRAM_BOT_TOKEN=123:ABC \
  --name sword-rewards-bot sword-rewards-bot
```

Works on any Docker host (Coolify, Dokploy, Portainer, your own server).

---

## How it works

- On startup, the bot fetches the most recent transaction from the watched
  wallet and marks it as "already seen" — so it never spams historical
  rewards.
- Every `POLL_INTERVAL_MS` it asks `fullnode.mainnet.sui.io` for new
  outgoing transactions from the wallet and inspects each one's
  `balanceChanges` for positive `$SWORD` deltas.
- For each new outflow it posts the bundled `assets/rewards-claimed.jpg`
  image with a Markdown caption containing the amount, recipient address,
  a SuiScan link, and the "Click & Earn" link to your bot.

## Files

```
sword-rewards-bot/
├── index.js                 # the bot
├── package.json
├── Dockerfile               # for Fly.io / Docker hosts
├── fly.toml                 # Fly.io config
├── .dockerignore
├── .env.example
├── README.md
└── assets/
    └── rewards-claimed.jpg
```
