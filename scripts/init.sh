#!/bin/bash
source /home/steam/server/functions.sh

check_server_folder_permissions

cat /branding

handle_backups

install_or_update_server

build_settings

wine_boot

term_handler() {
    LogAction "Stopping Voyagers of Nera..."

    pkill -INT -f 'BoatGameServer-Win64-Shipping'

    tail --pid="$SERVER_PID" -f /dev/null 2>/dev/null
}

tail -n 0 -F "${SERVER_DIR}/BoatGame/Saved/Logs/BoatGame.log" 2>/dev/null &
TAIL_PID=$!

trap 'term_handler' TERM INT

/home/steam/server/start.sh &
SERVER_PID="$!"

wait "$SERVER_PID"

sleep 1
kill "$TAIL_PID" 2>/dev/null