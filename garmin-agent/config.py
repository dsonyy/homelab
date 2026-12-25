import os
from pathlib import Path

from dotenv import load_dotenv

TENANT = os.environ.get("GARMIN_TENANT")
if not TENANT:
    raise SystemExit("GARMIN_TENANT is not set (e.g. GARMIN_TENANT=me)")

TENANT_DIR = Path(__file__).parent / "tenants" / TENANT
SECRETS_DIR = TENANT_DIR / "secrets"

load_dotenv(TENANT_DIR / ".env")

os.environ.setdefault("GARMIN_TOKEN_DIR", str(SECRETS_DIR))
os.environ.setdefault("GDRIVE_TOKEN_FILE", str(SECRETS_DIR / "gdrive_token.json"))
