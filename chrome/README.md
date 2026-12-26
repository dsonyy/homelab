# chrome

Headless Chrome for agents: starts on the first connection to `127.0.0.1:9222`, stops after
8h without any connection, never opens a window, keeps its logins in `~/.local/share/agent-chrome`.

`chrome-proxy.socket` holds port 9222. The first connection starts `chrome-proxy`, which starts
`chrome` on the internal port 9223 and forwards to it. An open connection counts as use, so
Chrome stays up as long as a Claude session that has used the browser is open.

If Chrome fails to start 3 times within 5 minutes, the socket gives up instead of looping.
After fixing the cause, run `systemctl --user reset-failed` and `systemctl --user restart chrome-proxy.socket`.

To see a tab or log in to a site, run `ssh -L 9222:127.0.0.1:9222 <box>` on the laptop,
open `chrome://inspect` in Chrome there, add `localhost:9222` under Configure and click inspect.
