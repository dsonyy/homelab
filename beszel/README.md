# beszel (test)

Lightweight homelab monitor: alerts to Telegram when a service goes down, the
box reboots, or disk fills up. Bound to 127.0.0.1; reach the web UI over
Tailscale. A trial - deliberately NOT wired into `setup`. Needs docker.

## First run
1. `./run.sh` - starts the hub on 127.0.0.1:8090 and the agent.
2. Open http://127.0.0.1:8090 over Tailscale and create the admin account.
3. Add this box as a system; copy the public key it shows into a `.env` here
   as `BESZEL_KEY=...`, then `./run.sh` again so the agent picks it up.
4. Settings -> Notifications -> add a Shoutrrr URL:
   `telegram://<bot-token>@telegram?chats=<chat-id>`
5. Turn on the alerts you want: system/agent down (catches reboot), disk usage.

Caveat: Beszel's per-service "failed unit" alerting targets system units; our
services are systemd --user units - verify it sees them, otherwise cover
per-service down-detection with a systemd `OnFailure=` Telegram hook.

`BESZEL_KEY` and the Telegram token live in a gitignored `.env` here.
