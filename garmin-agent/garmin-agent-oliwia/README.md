# garmin-agent

Daily export of Garmin Connect health data to Google Drive, with a Telegram summary.

Each run collects one day of metrics (steps, heart rate, sleep, stress, body battery,
HRV, training readiness, activities, and more) and writes two artifacts to a Drive folder:

- `<prefix>-<date>.json` — full raw export for that day
- `<prefix>-<year>.xlsx` — one row per day, appended/updated, including sport-activity
  columns (count, sports, totals, and detail for the day's longest activity)

On a normal run it also sends a Telegram message summarizing the most recent day.

## How it picks the day

With no arguments, the agent lists the existing `<prefix>-<date>.json` files in the Drive
folder, finds the latest date, and processes every day from there through yesterday (local time).
If nothing missed, it does only yesterday. If no prior data exists, it does yesterday only.
This makes daily runs self-healing: if the machine was off for a week, the next run backfills
the gap automatically.

Telegram notification is sent only for yesterday, not for backfilled days.

## Requirements

- Python 3.12+ and [uv](https://docs.astral.sh/uv/)
- A Garmin Connect account
- A Google Cloud OAuth client (Desktop) with the Drive API enabled
- (Optional) A Telegram bot token and chat id

## Setup

Install dependencies into `.venv`:

```
uv sync
```

Create a `.env` file:

```
TELEGRAM_BOT_TOKEN="..."
TELEGRAM_CHAT_ID="..."

GDRIVE_CLIENT_SECRET_FILE="/path/to/oauth_client.json"
GDRIVE_FOLDER_ID="..."

GARMIN_EMAIL="you@example.com"
GARMIN_PASSWORD="..."
GARMIN_TOKEN_DIR="./secrets"
GARMIN_PREFIX="garmin"
```

## First run

Two credentials are established on first use and then cached:

- Garmin: logs in with email and password, saves tokens to `GARMIN_TOKEN_DIR`. Later runs
  reuse the tokens. If Garmin requires MFA, run once interactively to complete it.
- Google Drive: opens a browser for OAuth, saves the token to `secrets/gdrive_token.json`.
  Because the scope is `drive.file`, the app only sees files it created itself.

Run once by hand to complete both:

```
uv run main.py
```

## Usage

Normal run - auto-resume from last processed day, and notify for yesterday:

```
uv run main.py
```

Backfill from an explicit start date through yesterday:

```
uv run main.py --since 2026-01-01
```

## Scheduling

Runs as a systemd **user** timer, not cron. Cron silently drops a run if the machine is
asleep or off at the scheduled minute; `Persistent=true` makes systemd compare the last
run against the schedule on every boot and resume, and fire immediately if the slot was
missed.

`systemd/` holds template units, so one pair of files serves every checkout. The instance
name is the directory name under `~/services`:

```
mkdir -p ~/.config/systemd/user
cp systemd/garmin-agent@.{service,timer} ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now garmin-agent@garmin-agent.timer
```

For a second account, checked out at `~/services/garmin-agent-oliwia`:

```
systemctl --user enable --now garmin-agent@garmin-agent-oliwia.timer
```

User services stop at logout, so let them run unattended once:

```
sudo loginctl enable-linger $USER
```

Default schedule is 06:00 local. Garmin builds the daily summary asynchronously after the
watch syncs, so a run just after midnight would find nothing for the day that just ended,
park it as pending, and skip the Telegram notification.

Inspect:

```
systemctl --user list-timers 'garmin-agent@*'
journalctl --user -u garmin-agent@garmin-agent -n 50
systemctl --user start garmin-agent@garmin-agent.service   # run now
```
