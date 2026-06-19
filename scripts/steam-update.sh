#!/bin/bash
set -euo pipefail

export HOME=/home/gnp
export USER=gnp

STEAMCMD="/opt/steamcmd/steamcmd.sh"
INSTALL_DIR="${GNP_INSTALL_DIR:-/opt/games/server}"
APP_ID="${GNP_STEAM_APP_ID:-2278520}"
STEAM_USER="${GNP_STEAM_USER:-anonymous}"
STEAM_PASSWORD="${GNP_STEAM_PASSWORD:-}"
VALIDATE_ARG=()

if [ "${GNP_VALIDATE_FILES:-false}" = "true" ]; then
    VALIDATE_ARG=(validate)
fi

if [ ! -x "$STEAMCMD" ]; then
    echo "❌ SteamCMD introuvable : $STEAMCMD"
    exit 1
fi

mkdir -p "$INSTALL_DIR" /home/gnp/.steam /tmp/dumps

if [ "$STEAM_USER" = "anonymous" ]; then
    LOGIN_ARGS=(+login anonymous)
else
    LOGIN_ARGS=(+login "$STEAM_USER" "$STEAM_PASSWORD")
fi

echo "============================================================"
echo "📦 Mise à jour SteamCMD / Enshrouded"
echo "➡️ AppID        : $APP_ID"
echo "➡️ Install dir  : $INSTALL_DIR"
echo "➡️ User Steam   : $STEAM_USER"
echo "➡️ Validate     : ${GNP_VALIDATE_FILES:-true}"
echo "============================================================"

"$STEAMCMD" \
    +@sSteamCmdForcePlatformType windows \
    +force_install_dir "$INSTALL_DIR" \
    "${LOGIN_ARGS[@]}" \
    +app_update "$APP_ID" "${VALIDATE_ARG[@]}" \
    +quit

echo "✅ Mise à jour terminée."
