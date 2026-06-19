#!/bin/bash
set -euo pipefail

export HOME=/home/gnp
export USER=gnp

# Lowercase aliases for GNP if needed
export GNP_TZ="${GNP_TZ:-${gnp_tz:-Europe/Paris}}"
export GNP_PUID="${GNP_PUID:-${gnp_puid:-1000}}"
export GNP_PGID="${GNP_PGID:-${gnp_pgid:-1000}}"

export GNP_INSTALL_DIR="${GNP_INSTALL_DIR:-${gnp_install_dir:-/opt/games/server}}"
export GNP_STEAM_APP_ID="${GNP_STEAM_APP_ID:-${gnp_steam_app_id:-2278520}}"
export GNP_STEAM_USER="${GNP_STEAM_USER:-${gnp_steam_user:-anonymous}}"
export GNP_STEAM_PASSWORD="${GNP_STEAM_PASSWORD:-${gnp_steam_password:-}}"
export GNP_GAME_UPDATE="${GNP_GAME_UPDATE:-${gnp_game_update:-true}}"
export GNP_VALIDATE_FILES="${GNP_VALIDATE_FILES:-${gnp_validate_files:-false}}"

export GNP_SERVER_NAME="${GNP_SERVER_NAME:-${gnp_server_name:-GNP Enshrouded Server}}"
export GNP_SERVER_PASSWORD="${GNP_SERVER_PASSWORD:-${gnp_server_password:-}}"
export GNP_MAX_PLAYERS="${GNP_MAX_PLAYERS:-${gnp_max_players:-16}}"

export GNP_GAME_PORT="${GNP_GAME_PORT:-${gnp_game_port:-15636}}"
export GNP_QUERY_PORT="${GNP_QUERY_PORT:-${gnp_query_port:-15637}}"

export GNP_USE_WINE="${GNP_USE_WINE:-${gnp_use_wine:-true}}"
export GNP_WINEPREFIX="${GNP_WINEPREFIX:-${gnp_wineprefix:-/opt/wine/enshrouded}}"
export GNP_WINEARCH="${GNP_WINEARCH:-${gnp_winearch:-win64}}"
export GNP_DISPLAY="${GNP_DISPLAY:-${gnp_display:-:99}}"
export GNP_XVFB_RESOLUTION="${GNP_XVFB_RESOLUTION:-${gnp_xvfb_resolution:-1024x768x16}}"
export GNP_WINEDEBUG="${GNP_WINEDEBUG:-${gnp_winedebug:--all}}"
export GNP_START_ARGS="${GNP_START_ARGS:-${gnp_start_args:-}}"

ln -snf "/usr/share/zoneinfo/${GNP_TZ}" /etc/localtime || true
echo "${GNP_TZ}" > /etc/timezone || true

if [ "$(id -u gnp)" != "${GNP_PUID}" ]; then
    usermod -u "${GNP_PUID}" gnp
fi

if [ "$(id -g gnp)" != "${GNP_PGID}" ]; then
    groupmod -g "${GNP_PGID}" gnp
fi

mkdir -p /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

mkdir -p "${GNP_INSTALL_DIR}" /opt/games/config "${GNP_WINEPREFIX}" /home/gnp/.steam /tmp/dumps /opt/steamcmd
chown -R gnp:gnp "${GNP_INSTALL_DIR}" /opt/games/config /opt/wine /home/gnp/.steam /tmp/dumps /opt/steamcmd

cat <<EOF
============================================================
🚀 Démarrage image GNP - Enshrouded
➡️ User       : GNP (${GNP_PUID}:${GNP_PGID})
➡️ HOME       : /home/gnp
➡️ Server dir : ${GNP_INSTALL_DIR}
➡️ Config dir : /opt/games/config
➡️ Wine prefix: ${GNP_WINEPREFIX}
➡️ Display    : ${GNP_DISPLAY}
============================================================
EOF

if [ "${GNP_GAME_UPDATE}" = "true" ]; then
    gosu gnp /scripts/steam-update.sh
else
    echo "⏭️ Mise à jour SteamCMD désactivée (GNP_GAME_UPDATE=false)."
fi

gosu gnp /scripts/write-config.sh

exec gosu gnp /scripts/start-server.sh
