#!/bin/sh
set -e

BACKUP_DIR="/YOUR/PROFILE/BACKUP/DIRECTORY"
RAM_DIR="/dev/shm/RAMProfileDirectory"
LOCK_FILE="/tmp/zenbackup.lock"
SKIP_LOGINS_FILE="/tmp/skip_logins.flag"

mkdir -p "$RAM_DIR"

if [ -e "$LOCK_FILE" ]; then
    while [ -e "$LOCK_FILE" ]; do sleep 1; done
fi

touch "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

rsync -a --delete "$BACKUP_DIR/" "$RAM_DIR/"

# Skip logins on the next autosave
touch "$SKIP_LOGINS_FILE"

echo "✅ Restore successful: RAM profile matches backup."
rm -f "$LOCK_FILE"
