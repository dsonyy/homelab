import html
import json
import logging
import os
import socket
import socketserver
import subprocess
import threading
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

TOKEN = os.environ["TELEGRAM_BOT_TOKEN"]
CHAT_ID = int(os.environ["TELEGRAM_CHAT_ID"])
AGENT_UID = int(os.environ["AGENT_UID"])
QUEUE = Path(os.environ["STATE_DIRECTORY"]) / "queue.json"
SOCKET = Path(os.environ["RUNTIME_DIRECTORY"]) / "socket"
API = os.environ.get("TELEGRAM_API", "https://api.telegram.org")
APPROVAL_SECONDS = 300
MAX_COMMAND = 3000
ROOT_ENV = {"HOME": "/root", "LANG": "C.UTF-8", "PATH": "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin"}

log = logging.getLogger("sudo-broker")
queue: list[dict] = json.loads(QUEUE.read_text()) if QUEUE.exists() else []
queued = threading.Condition()
pending: dict[int, dict] = {}
pending_lock = threading.Lock()

# IPv6 routes to Telegram intermittently blackhole on this network
_getaddrinfo = socket.getaddrinfo
socket.getaddrinfo = lambda host, port, family=0, *args, **kwargs: _getaddrinfo(host, port, socket.AF_INET, *args, **kwargs)


def api(method: str, **params):
    data = urllib.parse.urlencode(params).encode()
    with urllib.request.urlopen(f"{API}/bot{TOKEN}/{method}", data, timeout=90) as resp:
        return json.load(resp)["result"]


def shown(message: dict) -> tuple:
    rows = message.get("reply_markup", {}).get("inline_keyboard", [])
    return message.get("text"), [[(b["text"], b.get("callback_data")) for b in row] for row in rows]


def ask(command: str) -> str:
    buttons = [[{"text": "✅ Yes", "callback_data": "sudo:yes"}, {"text": "❌ No", "callback_data": "sudo:no"}]]
    request = {"decided": threading.Event(), "decision": "timed out"}
    with pending_lock:
        message = api("sendMessage", chat_id=CHAT_ID, parse_mode="HTML", text=f"Run as root?\n<pre>{html.escape(command)}</pre>",
                      reply_markup=json.dumps({"inline_keyboard": buttons}))
        pending[message["message_id"]] = request | {"shown": shown(message)}
        request = pending[message["message_id"]]
    request["decided"].wait(APPROVAL_SECONDS)
    with pending_lock:
        del pending[message["message_id"]]
        decision = request["decision"]
    mark = "✅ approved" if decision == "yes" else f"❌ {decision}"
    try:
        api("editMessageText", chat_id=CHAT_ID, message_id=message["message_id"], parse_mode="HTML",
            text=f"{mark}\n<pre>{html.escape(command)}</pre>")
    except Exception:
        log.exception("could not update the message")
    return decision


def tapped(query: dict) -> None:
    message = query.get("message", {})
    with pending_lock:
        request = pending.get(message.get("message_id"))
        if query["from"]["id"] == CHAT_ID and message.get("chat", {}).get("id") == CHAT_ID and request and not request["decided"].is_set():
            # the agent holds the bot token too, so it can edit the message; a tap counts only for what was sent
            if shown(message) != request["shown"]:
                request["decision"] = "refused, the message was changed"
            else:
                request["decision"] = "yes" if query["data"] == "sudo:yes" else "refused"
            request["decided"].set()
    try:
        api("answerCallbackQuery", callback_query_id=query["id"])
    except urllib.error.HTTPError:
        log.info("callback query expired")


def run(command: str) -> dict:
    command = command.strip()
    hidden = any(unicodedata.category(c) in ("Cc", "Cf", "Zl", "Zp") and c not in "\n\t" for c in command)
    if not command or len(command) > MAX_COMMAND or hidden:
        return {"code": 126, "output": "sudo broker: empty, too long or hidden characters\n"}
    decision = ask(command)
    log.info(f"{decision}: {command}")
    if decision != "yes":
        return {"code": 126, "output": f"sudo broker: {decision}\n"}
    done = subprocess.run(["/bin/bash", "-c", command], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=ROOT_ENV, cwd="/root")
    return {"code": done.returncode, "output": done.stdout.decode(errors="replace")}


def updates_since(offset: int) -> list[dict]:
    with queued:
        queue[:] = [u for u in queue if u["update_id"] >= offset]
        save()
        queued.wait_for(lambda: queue, timeout=50)
        return list(queue)


def save() -> None:
    fresh = QUEUE.with_suffix(".new")
    fresh.write_text(json.dumps(queue))
    fresh.replace(QUEUE)


def poll() -> None:
    offset = 0
    while True:
        try:
            updates = api("getUpdates", offset=offset, timeout=60, allowed_updates=json.dumps(["message", "callback_query"]))
            for update in updates:
                query = update.get("callback_query")
                if query and query.get("data", "").startswith("sudo:"):
                    tapped(query)
                else:
                    with queued:
                        if update["update_id"] not in [u["update_id"] for u in queue]:
                            queue.append(update)
                            save()
                        queued.notify_all()
                offset = update["update_id"] + 1
        except Exception:
            log.exception("polling failed")
            time.sleep(10)


class Handler(socketserver.StreamRequestHandler):
    def handle(self) -> None:
        request = json.loads(self.rfile.readline())
        try:
            answer = run(request["run"]) if "run" in request else updates_since(request["updates"])
        except Exception as e:
            log.exception("request failed")
            answer = {"code": 1, "output": f"sudo broker: {type(e).__name__}\n"} if "run" in request else []
        self.wfile.write(json.dumps(answer).encode() + b"\n")


class Server(socketserver.ThreadingUnixStreamServer):
    daemon_threads = True


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    SOCKET.unlink(missing_ok=True)
    os.umask(0o077)
    server = Server(str(SOCKET), Handler)
    os.chown(SOCKET, AGENT_UID, -1)
    threading.Thread(target=poll, daemon=True).start()
    server.serve_forever()


if __name__ == "__main__":
    main()
