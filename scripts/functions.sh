#!/bin/bash

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

check_server_folder_permissions() {
    if [ -n "$(find $BASE_DIR ! -type l ! -writable -print -quit 2>/dev/null)" ]; then
        LogError "Folder voyagers-of-nera is not writable by user $(id -u):$(id -g)"
        LogError "Give the folder you mounted to that user, e.g. sudo chown -R $(id -u):$(id -g) ./voyagers-of-nera"
        exit 1
    fi
}

is_server_installed() {
    [ -f "$SERVER_DIR/BoatGame/Binaries/Win64/BoatGameServer-Win64-Shipping.exe" ]
}

do_install_server() {
    LogAction "Installing server"

    local app_id=3937860

    local args=(
        -os windows
        -osarch 64
        -dir "${SERVER_DIR}"
        -app "${app_id}"
        -validate
    )

    LogInfo "Depot Downloader Args: ${args[*]}"

    if ! /depotdownloader/DepotDownloader "${args[@]}"; then
        LogError "Server install failed"
        return 1
    fi

    LogSuccess "Server installed"
}

install_or_update_server() {
    if [ "${UPDATE_ON_START:-false}" = "true" ] || ! is_server_installed; then
        if ! do_install_server; then
            is_server_installed || exit 1
            LogWarn "Update failed, starting the installed version"
        fi
    else
        LogWarn "UPDATE_ON_START is false, skipping server update"
    fi
}

wine_boot() {
    if [ ! -f "$WINEPREFIX/system.reg" ]; then
        LogAction "Setting up Wine"
        wineboot --init && wineserver -w
    fi
}

generate_settings_file() {
    LogAction "Generating Config Files"
    local config_dir="$SERVER_DIR/BoatGame/Saved/PersistedData/CustomConfig"
    local custom_game_settings="$config_dir/CustomGameUserSettings.ini"
    
    mkdir -p "$config_dir"
    touch "$config_dir/CustomHostServerUserSettings.ini"

    if [[ ! -f "$custom_game_settings" ]]; then
        cp "$SERVER_DIR/BoatGame/CustomGameUserSettings.ini.template" "$custom_game_settings"
    fi
}

crud_wrapper() {
    local file=$1 section=$2 key=$3 value=$4
    local config_dir="$SERVER_DIR/BoatGame/Saved/PersistedData/CustomConfig"

    [[ -f "$config_dir/$file" ]] || { LogError "Unable to find config $file"; return 0; }

    crudini --set --ini-options=nospace "$config_dir/$file" "$section" "$key" "$value"
}

build_settings() {
    generate_settings_file

    LogAction "Applying Applicable Server Settings"

    local server_settings="/Script/BoatGame.BGCustomHostServerSettings"

    [[ -n "${SERVER_NAME:-}" ]] && crud_wrapper CustomHostServerUserSettings.ini "$server_settings" HostServerDisplayName "$SERVER_NAME"
    [[ -v SERVER_PASSWORD ]] && crud_wrapper CustomHostServerUserSettings.ini "$server_settings" HostServerPassword "$SERVER_PASSWORD"
    [[ -n "${MAX_PLAYERS:-}" ]] && crud_wrapper CustomHostServerUserSettings.ini "$server_settings" MaxPlayers "$MAX_PLAYERS"
    [[ -n "${AUTOSAVE_TIMER:-}" ]] && crud_wrapper CustomHostServerUserSettings.ini "$server_settings" AutosaveTimerSeconds "$AUTOSAVE_TIMER"
}

do_create_backup() {
    LogAction "Creating Server Backup"
    local name="backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    local save_dir="${SERVER_DIR}/BoatGame/Saved"

    if [[ ! -d "$save_dir/PersistedData" ]]; then
        LogWarn "Nothing to back up yet, skipping"
        return 0
    fi

    mkdir -p "$BACKUP_DIR" || return 1

    if tar -czf "$BACKUP_DIR/$name.tmp" -C "$save_dir" "PersistedData"; then
        mv "$BACKUP_DIR/$name.tmp" "$BACKUP_DIR/$name"
    else
        rm -f "$BACKUP_DIR/$name.tmp"
        LogError "WARN: backup failed" >&2
        return 1
    fi
}

do_rotate_backup() {
    local num_backups=${BACKUPS_TO_KEEP:-5}
    ls -1t "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null \
        | tail -n +$((num_backups + 1)) | xargs -r rm -f
}

handle_backups() {
    do_create_backup
    do_rotate_backup
}