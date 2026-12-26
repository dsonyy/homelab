# chrome

Headless Chrome for agents: starts with the system, never opens a window, keeps its
logins in `~/.local/share/agent-chrome`. Agents drive it on `127.0.0.1:9222`.

To see a tab or log in to a site, run `ssh -L 9222:127.0.0.1:9222 <box>` on the laptop,
open `chrome://inspect` in Chrome there, add `localhost:9222` under Configure and click inspect.
