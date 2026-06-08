# Aquatopos backend

PHP scripts on the Network Solutions hosting (under one of Matías' domains).

## Files

- `schema.sql` — reference DDL. Tables are also auto-created by `s1.php` / `s0.php` on first call.
- `db_config.example.php` — template for credentials. Copy to `db_config.php` and fill in.
- `db.php` — DB helper used by all endpoints.
- `s1.php` — called by the ESP32 when pumps are running. Sets `pump_status = 1`.
- `s0.php` — called by the ESP32 when pumps are off. Sets `pump_status = 0`.
- `read.php` — called by the Android app. Returns current state as JSON.

## Setup

1. Upload everything **except** `db_config.example.php` and the smoke-test scripts to a folder on the hosting (e.g. `/aquatopos/`).
2. Copy `db_config.example.php` to `db_config.php` on the server, fill in real DB credentials and `API_KEY`.
3. HTTPS on the domain — Matías has installed a commercial SSL certificate, so this is already in place.
4. Smoke test from any machine:
   - Bash: `./smoke_test.sh https://<domain>/aquatopos <API_KEY>`
   - PowerShell: `.\smoke_test.ps1 -BaseUrl https://<domain>/aquatopos -ApiKey <API_KEY>`

Both scripts walk the same six steps (read, s1, read, s0, read, wrong-key) and exit non-zero on failure.

## Generating an API_KEY

Run once and paste the result into both `db_config.php` (`define('API_KEY', '...')`) and the ESP32 sketch:

- PowerShell:
  ```
  -join ((1..32) | ForEach-Object { '{0:x}' -f (Get-Random -Maximum 16) })
  ```
- Linux/macOS:
  ```
  openssl rand -hex 16
  ```

## ESP32 contract

Every 2 minutes, the circuit calls one of:

- `GET https://<domain>/aquatopos/s1.php?key=<API_KEY>` if pumps are on
- `GET https://<domain>/aquatopos/s0.php?key=<API_KEY>` if pumps are off

Response body is `ok` on success, otherwise a plain-text error.
HTTP 403 means the API key is wrong or missing.
