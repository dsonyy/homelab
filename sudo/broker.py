#!/usr/bin/env python3
import html
import json
import os
import subprocess
import time
import urllib.parse
import urllib.request
from pathlib import Path

TOKEN = os.environ["TELEGRAM_BOT_TOKEN"]
CHAT_ID = os.environ["TELEGRAM_CHAT_ID"]
STATE = Path(os.environ.get("STATE_DIR", Path.home() / ".local/state/sudo-broker"))
REQ, DEC, RES = STATE / "requests", STATE / "decisions", STATE / "results"
TIMEOUT = 300


def api(method, **params):
    data = urllib.parse.urlencode(params).encode()
    url = f"https://api.telegram.org/bot{TOKEN}/{method}"
    with urllib.request.urlopen(url, data, timeout=30) as r:
        return json.load(r)["result"]


def handle(rid, cmd):
    esc = html.escape(cmd)
    kb = {"inline_keyboard": [[
        {"text": "✅ Yes", "callback_data": f"sudo:{rid}:yes"},
        {"text": "❌ No", "callback_data": f"sudo:{rid}:no"},
    ]]}
    m = api("sendMessage", chat_id=CHAT_ID, parse_mode="HTML",
            text=f"Run as root?\n<pre>{esc}</pre>", reply_markup=json.dumps(kb))
    mid = m["message_id"]
    dec = DEC / rid
    deadline = time.time() + TIMEOUT
    while time.time() < deadline and not dec.exists():
        time.sleep(1)
    decision = dec.read_text().strip() if dec.exists() else "timeout"
    dec.unlink(missing_ok=True)
    if decision == "yes":
        p = subprocess.run(["bash", "-lc", cmd], capture_output=True, text=True)
        out = (p.stdout + p.stderr).strip()
        (RES / rid).write_text(f"{p.returncode}\n{out}")
        api("editMessageText", chat_id=CHAT_ID, message_id=mid, parse_mode="HTML",
            text=f"✅ ran as root (rc {p.returncode}):\n<pre>{esc}</pre>\n<pre>{html.escape(out[:1000])}</pre>")
    else:
        (RES / rid).write_text(f"126\n{decision}")
        api("editMessageText", chat_id=CHAT_ID, message_id=mid, parse_mode="HTML",
            text=f"❌ {decision}:\n<pre>{esc}</pre>")


def main():
    for d in (REQ, DEC, RES):
        d.mkdir(parents=True, exist_ok=True)
    seen = set()
    while True:
        for f in sorted(REQ.glob("*")):
            rid = f.name
            if rid in seen:
                continue
            seen.add(rid)
            cmd = f.read_text().strip()
            f.unlink(missing_ok=True)
            try:
                handle(rid, cmd)
            except Exception as e:
                (RES / rid).write_text(f"1\nbroker error: {e}")
        time.sleep(1)


if __name__ == "__main__":
    main()
