<p align="center"><img src="assets/banner.png" alt="Paywarr Stats" width="760"></p>

# Paywarr Stats

[![Tests](https://github.com/Lolles1911/Paywarr-stats/actions/workflows/tests.yml/badge.svg)](https://github.com/Lolles1911/Paywarr-stats/actions/workflows/tests.yml)

**Every customer's own watch statistics, on a page in the Paymenter client area.**

![The "My stats" page](screenshots/stats.png)

A [Paymenter](https://paymenter.org) extension that adds **My stats** to the
client area. [Tracearr](https://github.com/connorgallopo/tracearr) collects
what is watched on your Plex, Jellyfin and Emby servers, and
[Silo](https://github.com/Silo-Server/silo-server) records it itself; Paywarr
Stats shows each customer their own part of it:

- Watch time and plays for the last 7 days, the last 30 days and all time,
  plus movies and episodes watched and their current and longest streak
- When they watch: per weekday and time of day, with their favourite of each
- Their favourite genres, and where they watch (devices, and how much plays
  directly without converting)
- Their shows, with posters and how far they are ("14 of 18 episodes")
- What they watched recently, with posters: each show or movie once, with
  episode, date and how much of it
- **See all**: every play they made, with search, period, server and
  movies or episodes, 25 to a page
- **Check my playback**: for what they play right now, whether it plays
  directly or is converted, why, and what to do about it
- In December and January, their year in review (also by mail in the first
  week of December)

For you, in Paymenter's admin: a **Stats overview** of everyone together, and
pages **per customer** (what they watch, when, on which apps and devices,
what they paid, requests, Discord and tickets), **per media server**, and
**rankings and trends** (who watches less than before and may be about to
stop). See [the admin pages](docs/overview.md).

Customers log in to Paymenter as usual, Discord included through
[Paywarr](https://github.com/Lolles1911/Paywarr), and need no Tracearr or Silo
admin account.

## Playback diagnostics and overview cards

On **Stats overview**, **Streaming now** shows the playback method and details
reported by Tracearr or Silo. Tracearr can also report live buffering. When it
reports transcode speed below real time during buffering, the card highlights
that measurement. In **Viewing per customer**, a device estimate uses 60 days
of plays and appears after at least five measured sessions on the same app
and device.

Use **Edit widgets** on the staff overview to drag its summary cards or move
them with the arrow buttons. Card width and order are saved for the current
staff account in the browser.

## What it needs

| | |
|---|---|
| **Paymenter** | v1.5.9 or newer |
| **[Paywarr](https://github.com/Lolles1911/Paywarr)** | Knows which Plex, Jellyfin, Emby and Silo users belong to which customer. Paywarr Stats reads that, so it only works next to Paywarr |
| **[Tracearr](https://github.com/connorgallopo/tracearr)** | For Plex, Jellyfin and Emby: running and connected to your media servers, reachable from Paymenter (it can stay on your own network) |
| **[Silo](https://github.com/Silo-Server/silo-server)** | For Silo: nothing extra, Silo records plays itself. Paymenter needs to reach Silo and an API key |

You need Tracearr, Silo or both, depending on what your customers use.

## Installation

1. **Get the repo and install it** (Paymenter in `/opt/paymenter`; on Docker,
   give the folder with Paymenter's `docker-compose.yml` instead):

   ```bash
   git clone https://github.com/Lolles1911/Paywarr-stats.git /opt/paywarr-stats
   bash /opt/paywarr-stats/install.sh /opt/paymenter
   ```

2. **Make the keys:**
   - Tracearr: Settings → Data & API → API → **Generate key**. It starts with
     `trr_pub_` and can only read.
   - Silo: Admin → API Keys → **Create API Key** on your admin account. **Full
     access** gives everything; a key with only `admin:monitor:read` gives the
     numbers and history but no posters or genres. The key Paywarr uses for
     Silo works too.
3. **Install it in Paymenter:** Admin → Extensions → **Available Extensions** →
   Paywarr Stats → **Install**.
4. **Set it up:** open it, fill in **Tracearr URL (internal)** (e.g.
   `http://192.168.1.10:3000`) and **Tracearr API key**, and/or **Silo URL
   (internal)** (Silo's own port, e.g. `http://192.168.1.10:8090`) and **Silo
   API key**. Turn on **Enabled** and save. Tracearr set in Paywarr, or a Silo
   server in Paywarr? Then those fields can stay empty here: Paywarr's are used
   (Silo: from 1.17.1).

**My stats** then appears in the client area menu and in the top bar, next to
Home and Shop, for customers with a Paywarr subscription.

## Updating

```bash
cd /opt/paywarr-stats && git pull && bash install.sh /opt/paymenter
```

The version before is kept in `extensions/Others/.PaywarrStats.previous`; if
anything fails during the update, the installed version stays in place.

What changed in each version is on the
[Releases](https://github.com/Lolles1911/Paywarr-stats/releases) page.

## Documentation

| | |
|---|---|
| [Stats overview, admin pages and reminders](docs/overview.md) | The year in review, the staff overview, the admin pages per customer, per server and trends, and reminding customers who watch nothing |
| [How it works](docs/how-it-works.md) | Where the numbers come from, and troubleshooting |
| [Tests and files](docs/development.md) | Running the tests, and what each file does |
| [CHANGELOG](CHANGELOG.md) | What changed in each version |

## License

[MIT](LICENSE).
