#!/bin/sh
set -e

case "$OWNER_STEAMID" in
  ''|*[!0-9]*) echo "OWNER_STEAMID must be a SteamID64 (digits only)" >&2; exit 1 ;;
esac

dst="/home/scp/.config/SCP Secret Laboratory/config/7777"
mkdir -p "$dst"
for f in /server-config/*; do
  sed "s/\${OWNER_STEAMID}/$OWNER_STEAMID/g" "$f" > "$dst/$(basename "$f")"
done

exec ./LocalAdmin 7777 --acceptEULA --useDefault
