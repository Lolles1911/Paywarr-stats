# Tests and files

## Tests

```bash
tests/run.sh                  # requires php 8.3+, python3, curl
tests/install_test.sh         # install.sh against a pretend Paymenter folder
tests/integration/run.sh      # requires Docker, Node and Playwright with Chromium
```

The scenarios run the extension against `tests/tracearr_stub.py`, written from
Tracearr's source (public API v2 and the image proxy) and Silo's API contract, with small stand-ins for
Paymenter and Laravel in `tests/shims.php`.

The integration test starts Paywarr's public image (a real Paymenter) with this
checkout's extension mounted over the one it ships, and checks the routes,
signing in, and who may open what: anonymous, a customer, staff with only one of
the two permissions, staff with both, and the admin, by direct URL and by a
Refresh after the role lost the permission, and "Check account" on a
customer's card. No media server is connected there;
the numbers are the scenarios' job.

GitHub runs both, and `php -l` on every PHP file, on every push.

## Files

| File | Contents |
|---|---|
| `extensions/Others/PaywarrStats/PaywarrStats.php` | The extension: settings, menu item, page, posters |
| `extensions/Others/PaywarrStats/PlaySource.php` | What Paywarr Stats asks of the watch data, in Tracearr's field names |
| `extensions/Others/PaywarrStats/TracearrClient.php` | The calls to Tracearr |
| `extensions/Others/PaywarrStats/TautulliClient.php` | The same from Tautulli (Plex, Paywarr's choice); `tests/stub_tautulli.py` stands in for it |
| `extensions/Others/PaywarrStats/SiloClient.php` | The calls to Silo |
| `extensions/Others/PaywarrStats/AdminOverview.php` | The staff overview: gathers Silo and Tracearr, linked to customers |
| `extensions/Others/PaywarrStats/BusinessOverview.php` | The staff overview's business part, from Paymenter's subscriptions and invoices |
| `extensions/Others/PaywarrStats/TitleKey.php` | Which show or movie a play is: by ID, else name and year |
| `extensions/Others/PaywarrStats/PeopleStats.php` | The admin pages' numbers: per customer, per server, trends |
| `extensions/Others/PaywarrStats/Concerns/People.php` | Gathers 60 days of plays from Tracearr and Silo and Paymenter's side of each customer |
| `extensions/Others/PaywarrStats/Concerns/Wrapped.php` | The year in review: the section in My stats, the mails, the server's year |
| `extensions/Others/PaywarrStats/Concerns/History.php` | "See all": the customer's plays with search, filters and pages (`/stats/history`) |
| `extensions/Others/PaywarrStats/Concerns/Playback.php` | "Check my playback": the customer's own streams now, with advice (`/stats/playback`) |
| `extensions/Others/PaywarrStats/PlaybackCheck.php` | Which streams are the customer's, and the advice for each (pure logic) |
| `extensions/Others/PaywarrStats/Concerns/AccountCheck.php` | Checks My stats for one customer, step by step ("Check account" and `tools/stats-check.php`) |
| `extensions/Others/PaywarrStats/Admin/Pages/` | The admin pages: Viewing per customer, Viewing per server, Rankings and trends |
| `extensions/Others/PaywarrStats/Admin/StatsPage.php` | What the admin pages share: both menu groups, Refresh, bars and lists |
| `extensions/Others/PaywarrStats/routes.php` | `/stats`, `/stats/history`, `/stats/admin` and their posters |
| `extensions/Others/PaywarrStats/lang/da.json` | Danish |
| `install.sh` | Copies the extension into Paymenter |
| `tools/stats-check.php` | The account check on the server's command line |
| `tests/` | Tracearr and Silo stub, stand-ins and scenarios |
| `tests/integration/` | The test in a real Paymenter (`run.sh` sets it up, `access.cjs` signs in and opens the pages) |
| `assets/` | Banner and the picture GitHub shows when the project is shared |

[← Paywarr Stats](../README.md)
