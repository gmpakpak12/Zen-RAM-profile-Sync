#!/bin/sh
set -e

SOURCE_DIR="/dev/shm/RAMProfileDirectory"
BACKUP_DIR="/YOUR/PROFILE/BACKUP/DIRECTORY"
LOCK_FILE="/tmp/zenbackup.lock"
KEY_FILES="cookies.sqlite key4.db logins.json logins-backup.json sessionCheckpoints.json"

mkdir -p "$BACKUP_DIR"

if [ -e "$LOCK_FILE" ]; then
    echo "Backup already running — skipping save."
    exit 1
fi

touch "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

# Rsync backup including hidden and large key files atomically
rsync -a --delete "$SOURCE_DIR/" "$BACKUP_DIR/"

# Extra safety: explicitly copy key files again to ensure they exist
for f in $KEY_FILES; do
    if [ -f "$SOURCE_DIR/$f" ]; then
        cp -f "$SOURCE_DIR/$f" "$BACKUP_DIR/"
    fi
done

SAFE=1
for f in $KEY_FILES; do
    if [ ! -f "$BACKUP_DIR/$f" ]; then
        echo "⚠️ $f missing in backup!"
        SAFE=0
    fi
done

if [ "$SAFE" -eq 1 ]; then
    echo "✅ Backup done. Safe to shutdown."
else
    echo "⚠️ Backup done but some key files may be missing!"
fi

rm -f "$LOCK_FILE"
