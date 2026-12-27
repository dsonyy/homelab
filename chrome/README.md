# chrome

Chrome for agents, in a normal window on the desktop: starts on the first connection to `127.0.0.1:9222`, stops after
8h without any connection, keeps its logins in `~/.local/share/agent-chrome`.

`chrome-proxy.socket` holds port 9222. The first connection starts `chrome-proxy`, which starts
`chrome` on the internal port 9223 and forwards to it. An open connection counts as use, so
Chrome stays up as long as a Claude session that has used the browser is open.

If Chrome fails to start 3 times within 5 minutes, the socket gives up instead of looping.
After fixing the cause, run `systemctl --user reset-failed` and `systemctl --user restart chrome-proxy.socket`.

It is not headless because sites such as lufthansa.com block headless Chrome as a bot. It needs the
desktop session to be running.

To see a tab or log in to a site, use the window on the desktop. From another machine, run `ssh -L 9222:127.0.0.1:9222 <box>` on the laptop,
open `chrome://inspect` in Chrome there, add `localhost:9222` under Configure and click inspect.
