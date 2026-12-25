import os
from pathlib import Path

from dotenv import load_dotenv

N = os.environ.get("GARMIN_TENANT")
if not N:
    raise SystemExit("GARMIN_TENANT is not set (e.g. GARMIN_TENANT=1)")

load_dotenv(Path(__file__).resolve().parent.parent / "dotfiles" / ".env")

for key in ("GARMIN_EMAIL", "GARMIN_PASSWORD", "TELEGRAM_BOT_TOKEN", "TELEGRAM_CHAT_ID",
            "GDRIVE_CLIENT_SECRET_FILE", "GDRIVE_FOLDER_ID", "GARMIN_PREFIX"):
    val = os.environ.get(f"{key}_{N}")
    if val is not None:
        os.environ[key] = val

SECRETS_DIR = Path(__file__).parent / "secrets" / N
SECRETS_DIR.mkdir(parents=True, exist_ok=True)
os.environ.setdefault("GARMIN_TOKEN_DIR", str(SECRETS_DIR))
os.environ.setdefault("GDRIVE_TOKEN_FILE", str(SECRETS_DIR / "gdrive_token.json"))
