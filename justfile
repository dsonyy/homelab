services := "cos kk obsidian-sync navidrome webcam-alarm chrome github-backup.timer newsletter-digest.timer homelab-redeploy.timer"

# status of all homelab services
status:
    -systemctl --user --no-pager status {{services}}

# follow logs of one service, e.g. just logs cos
logs service:
    journalctl --user -u {{service}} -f

# restart one service, e.g. just restart cos
restart service:
    systemctl --user restart {{service}}

# pull latest and restart cos if it runs
update:
    git pull
    git submodule update --init
    systemctl --user try-restart cos

# (re)install and enable every service
install:
    for s in */install.sh; do bash "$s"; done
