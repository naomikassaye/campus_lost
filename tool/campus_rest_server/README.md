# Campus REST test server

A local stand-in for the Nominatim `/lookup` endpoint, used by the Android
development flavour and by tests. Node 22 or newer, no packages to install.
Coordinates are approximate test fixtures and names start with `[TEST]`.

## Start and stop

From the repository root:

    node tool/campus_rest_server/server.mjs

Stop it with `Ctrl+C`. It listens on `127.0.0.1:8787` only.

## Requests

    curl.exe "http://127.0.0.1:8787/health"
    curl.exe "http://127.0.0.1:8787/lookup?osm_ids=W44049500&format=jsonv2"

Use `curl` instead of `curl.exe` outside Windows.

| Request | Status |
| --- | --- |
| Supported campus ID | 200 |
| Missing or invalid ID, wrong or extra parameter | 400 |
| Well-formed but unknown ID, unknown route | 404 |
| Method other than GET | 405 |

## Simulating failures

Restart with `--mode=`: `empty`, `error` (500), `busy` (429), `slow`
(answers after `--delay-ms`, default 15000) or `malformed`. `ok` is normal.

    node tool/campus_rest_server/server.mjs --mode=slow

## Port already in use (PowerShell)

    Get-NetTCPConnection -LocalPort 8787 -State Listen |
      Select-Object OwningProcess
    Stop-Process -Id <OwningProcess>

The app always uses port 8787, so free the port rather than changing it.

## Physical Android device

    adb reverse tcp:8787 tcp:8787
    adb reverse tcp:9099 tcp:9099
    adb reverse tcp:8081 tcp:8081
    adb reverse tcp:9199 tcp:9199
    flutter run --flavor development -d <device-id> --dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1

## Tests

    node --test tool/campus_rest_server/server.test.mjs
