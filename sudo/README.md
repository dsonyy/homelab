# sudo (approval broker)

The agent never has root. When it needs a privileged command it calls
`sudo-request "<cmd>"`. The broker (running as root) sends you a Telegram message
with Yes/No buttons and runs the command ONLY after you tap Yes. You always have
the last word.

- `broker.py` - root service: watches requests, prompts you on Telegram, runs approved commands
- `sudo-request` - what the agent calls; blocks until you decide, returns the output + exit code
- `sudo.service` - systemd (system) unit template
- `install.sh` - renders and installs the root service (needs sudo once)

The broker sends the prompt directly; your tap is received by cos (the single
Telegram poller), which records the decision for the broker - so there is still
only one process polling Telegram.

Install (one-time, needs root): `./install.sh`. Staged - NOT installed in the
dry run; it needs root and belongs on the box at cutover.
