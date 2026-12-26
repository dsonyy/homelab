# vnc

Remote desktop for the headless 24/7 box. Bound to 127.0.0.1 only; reach it
over Tailscale (`tailscale ssh` tunnel or `ssh -L 5900:127.0.0.1:5900`).

`wayvnc` here targets wlroots compositors. On KDE Plasma 6 Wayland the more
reliable option is KDE's built-in Remote Desktop (KRDP/RDP): System Settings ->
Remote Desktop, then connect over Tailscale. Decide which before enabling.
