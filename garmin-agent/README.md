# garmin-agent

One codebase, multiple tenants. A tenant is just a number. Put one numbered set
of keys per tenant in the shared `dotfiles/.env`:

    GARMIN_EMAIL_1=...  GARMIN_PASSWORD_1=...  TELEGRAM_CHAT_ID_1=...  (tenant 1)
    GARMIN_EMAIL_2=...  GARMIN_PASSWORD_2=...  TELEGRAM_CHAT_ID_2=...  (tenant 2)

`TELEGRAM_CHAT_ID_<n>=""` turns Telegram off for that tenant.

The Google OAuth client JSON goes in as one line, in single quotes:

    GDRIVE_CLIENT_SECRET_1='{"installed":{...}}'

`config.py` reads `GARMIN_TENANT=<n>` and picks the `_<n>` keys. `install.sh`
finds every `GARMIN_EMAIL_<n>` and enables `garmin-agent@<n>.timer` (daily 06:00).
OAuth caches (Garmin login, Google Drive token) are files, kept per tenant in
`secrets/<n>/` (gitignored).

Add a tenant: add the next numbered set to `dotfiles/.env`, run `install.sh`,
then `GARMIN_TENANT=<n> uv run main.py` once to complete the Garmin + Drive login.
