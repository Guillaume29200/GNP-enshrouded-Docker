#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${GNP_INSTALL_DIR:-/opt/games/server}"
EXE="${INSTALL_DIR}/enshrouded_server.exe"

export HOME=/home/gnp
export USER=gnp
export WINEPREFIX="${GNP_WINEPREFIX:-/opt/wine/enshrouded}"
export WINEARCH="${GNP_WINEARCH:-win64}"
export DISPLAY="${GNP_DISPLAY:-:99}"
export WINEDEBUG="${GNP_WINEDEBUG:--all}"

mkdir -p "${WINEPREFIX}" /tmp/.X11-unix /tmp/dumps

if [ ! -f "${EXE}" ]; then
    echo "❌ enshrouded_server.exe introuvable dans ${INSTALL_DIR}"
    echo "➡️ Le téléchargement SteamCMD n'a probablement pas abouti."
    echo "➡️ Exécutables détectés :"
    find "${INSTALL_DIR}" -maxdepth 5 -type f -iname "*.exe" | sort || true
    exit 1
fi

cat <<EOF
============================================================
🖥️ Démarrage Xvfb
➡️ Display    : ${DISPLAY}
➡️ Resolution : ${GNP_XVFB_RESOLUTION:-1024x768x16}
============================================================
EOF

XVFB_PID=""
cleanup() {
    echo "🛑 Arrêt Enshrouded / Xvfb..."
    [ -n "${XVFB_PID}" ] && kill "${XVFB_PID}" >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM

Xvfb "${DISPLAY}" -screen 0 "${GNP_XVFB_RESOLUTION:-1024x768x16}" -nolisten tcp >/tmp/xvfb-enshrouded.log 2>&1 &
XVFB_PID=$!

for i in $(seq 1 30); do
    if xdpyinfo -display "${DISPLAY}" >/dev/null 2>&1; then
        echo "✅ Xvfb prêt."
        break
    fi
    sleep 1
    if [ "$i" = "30" ]; then
        echo "❌ Xvfb n'est pas prêt après 30 secondes."
        cat /tmp/xvfb-enshrouded.log || true
        exit 1
    fi
done

cat <<EOF
============================================================
🍷 Initialisation Wine
➡️ WINEPREFIX : ${WINEPREFIX}
➡️ WINEARCH   : ${WINEARCH}
➡️ WINEDEBUG  : ${WINEDEBUG}
============================================================
EOF

if [ ! -f "${WINEPREFIX}/system.reg" ]; then
    wineboot --init >/tmp/wineboot-enshrouded.log 2>&1 || true
else
    echo "✅ Wine prefix déjà initialisé, wineboot ignoré."
fi

ARGS=()
if [ -n "${GNP_START_ARGS:-}" ]; then
    # shellcheck disable=SC2206
    ARGS+=( ${GNP_START_ARGS} )
fi

cat <<EOF
============================================================
🎮 Démarrage Enshrouded Dedicated Server
➡️ Exe         : ${EXE}
➡️ Wine prefix : ${WINEPREFIX}
➡️ Server name : ${GNP_SERVER_NAME}
➡️ Max players : ${GNP_MAX_PLAYERS}
➡️ Game port   : ${GNP_GAME_PORT}/udp
➡️ Query port  : ${GNP_QUERY_PORT}/udp
============================================================
EOF

cd "${INSTALL_DIR}"
exec wine "${EXE}" "${ARGS[@]}"
