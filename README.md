# SCP: Secret Laboratory Dedicated Server (Docker)

Docker Compose setup for an SCP: Secret Laboratory dedicated server (Steam app 996560) on the stable (`public`) or `public-beta` branch. Runs as non-root user, config is versioned in this repo.

## Requirements

- Docker with Compose v2
- UDP port 7777 forwarded to the host

## Setup

```sh
echo "OWNER_STEAMID=<your SteamID64>" > .env
mkdir config && sudo chown 1000:1000 config
docker compose build --pull --no-cache
docker compose up -d
```

`OWNER_STEAMID` gets the `owner` role in Remote Admin. `./config` must be owned by UID 1000 before the first start, otherwise Docker creates it as root and the server can't write.

## Usage

| Task | Command |
|---|---|
| Logs | `docker compose logs -f scp` |
| Console (LocalAdmin) | `docker compose attach scp`, detach with `Ctrl+P`, `Ctrl+Q` |
| Stop | `docker compose down` |
| Update game | `docker compose build --pull --no-cache && docker compose up -d` |

Updating needs `--no-cache`: a plain `docker compose build` reuses the cached Steam download and keeps the old game version. Beta clients update automatically, so an outdated server can't be joined.

## Configuration

Edit the files in `server-config/`, not the ones under `config/`. They are copied to the server on every start, `${OWNER_STEAMID}` is replaced. Restart to apply:

```sh
docker compose restart scp
```

- `config_gameplay.txt`: server name, max players, gameplay. Set `contact_email` to get listed on the public server list.
- `config_remoteadmin.txt`: roles and members.

Config key reference: <https://techwiki.scpslgame.com/books/server-guides/page/2-gameplay-config-setup> (predates 15.0, the beta's own generated config wins on differences).

Branch: stable `public` by default; set `BETA=public-beta` in `.env` for the beta, then run the update command. Both share `./config` and `server-config/`. Config keys can differ between versions; check the server log after switching.

Other build args: `UID`/`GID` (default 1000).

## Data

`./config` holds all runtime state (bans, keys, LabAPI plugins) and logs:

- `config/SCP Secret Laboratory/LocalAdminLogs/7777/`: console log per start
- `config/SCP Secret Laboratory/ServerLogs/7777/`: one log per round

These contain player SteamIDs and IP addresses. `config/` is gitignored, never commit it.
