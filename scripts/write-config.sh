#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${GNP_INSTALL_DIR:-/opt/games/server}"
CONFIG_ROOT="/opt/games/config"
SERVER_JSON="${INSTALL_DIR}/enshrouded_server.json"

mkdir -p "${CONFIG_ROOT}"

cat <<EOF
============================================================
📝 Génération configuration Enshrouded
➡️ enshrouded_server.json : ${SERVER_JSON}
➡️ Serveur                : ${GNP_SERVER_NAME}
➡️ Joueurs max            : ${GNP_MAX_PLAYERS}
➡️ Port jeu               : ${GNP_GAME_PORT}/udp
➡️ Port query             : ${GNP_QUERY_PORT}/udp
============================================================
EOF

# slotCount is capped at 16 by the game.
jq -n \
    --arg     name       "${GNP_SERVER_NAME}" \
    --arg     password   "${GNP_SERVER_PASSWORD:-}" \
    --argjson gamePort   "${GNP_GAME_PORT}" \
    --argjson queryPort  "${GNP_QUERY_PORT}" \
    --argjson slotCount  "${GNP_MAX_PLAYERS}" \
    '{
        name:         $name,
        password:     $password,
        saveDirectory: "./savegame",
        logDirectory:  "./logs",
        ip:           "0.0.0.0",
        gamePort:     $gamePort,
        queryPort:    $queryPort,
        slotCount:    $slotCount
    }' > "${SERVER_JSON}"

cp "${SERVER_JSON}" "${CONFIG_ROOT}/enshrouded_server.json" || true

echo "✅ enshrouded_server.json généré."
