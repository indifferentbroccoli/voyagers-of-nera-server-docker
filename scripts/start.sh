#!/bin/bash
source /home/steam/server/functions.sh

cd "$SERVER_DIR" || exit 1

args=(
    -log
    -LoggingInShippingEnabled=true
    -port="${PORT:-7777}"
)

[[ "${NOSTEAM:-false}" = "true" ]] && args+=(-NOSTEAM)

LogAction "Starting server with args ${args[*]}"
wine "${SERVER_DIR}/BoatGame/Binaries/Win64/BoatGameServer-Win64-Shipping.exe" "${args[@]}"