#!/bin/sh
set -e

SOURCE_DIR="/dev/shm/RAMProfileDirectory"
MAIN_BACKUP_DIR="/YOUR/PROFILE/BACKUP/DIRECTORY" #Main backup rotating to RAM
MANUAL_BACKUP_DIR="/YOUR/SECONDARY/PROFILE/BACKUP/DIRECTORY" #Manual non-rotation backup
INTERVAL=120
LOCK_FILE="/tmp/zenbackup.lock"
SKIP_LOGINS_FILE="/tmp/skip_logins.flag"

# small delay to let things settle
sleep 10

mkdir -p "$MAIN_BACKUP_DIR" "$MANUAL_BACKUP_DIR"

while true; do
    if [ -e "$LOCK_FILE" ]; then
        sleep "$INTERVAL"
        continue
    fi

    touch "$LOCK_FILE"
    trap 'rm -f "$LOCK_FILE"' EXIT

    RSYNC_OPTS="--delete -a"
    if [ -e "$SKIP_LOGINS_FILE" ]; then
        RSYNC_OPTS="$RSYNC_OPTS --exclude='logins.json' --exclude='key4.db'"
        rm -f "$SKIP_LOGINS_FILE"
    fi

    if [ "$(ls -A "$SOURCE_DIR")" ]; then
        # Sync main backup
        rsync $RSYNC_OPTS "$SOURCE_DIR/" "$MAIN_BACKUP_DIR/"
        # Sync manual backup (always keep it up to date, independently of skip-logins)
        rsync --delete -a "$SOURCE_DIR/" "$MANUAL_BACKUP_DIR/"

        echo "$(date '+%F %T') ✅ Autosave completed (Main + Manual backups updated)"
    else
        echo "$(date '+%F %T') ⚠️ RAM profile empty — skipping autosave"
    fi

    rm -f "$LOCK_FILE"
    sleep "$INTERVAL"
done
