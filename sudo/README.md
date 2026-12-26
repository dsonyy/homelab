# sudo (approval broker)

When the agent needs root it calls `sudo-request "<cmd>"`. You get a Telegram message
with Yes/No, and the command runs only after you tap Yes. The agent gets the output
and the exit code. No answer within 5 minutes means no.

- `broker.py` - root service, the only process polling Telegram. It handles the taps
  itself and passes every other message to cos over a local socket.
- `sudo-request` - what the agent calls

The agent cannot approve for you: the code and settings the broker uses are copies owned
by root, and a tap counts only if it comes from you, under the message the broker sent,
with its text and buttons unchanged.

It does not cover the `docker` group: whoever is in it can become root without asking.

Run `./install.sh` once, and again after changing `broker.py` or the bot token. Only one
machine can poll the bot, so stop cos and the broker on the old one first. Without the
broker cos polls Telegram on its own.
