#!/bin/bash

# Zen-RAM-profile-Sync Installer
# Author: Edward Von Josef Tabang

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Zen-RAM-profile-Sync Installation...${NC}"

# 1. Check for root privileges
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}This script must be run as root (use sudo).${NC}"
   exit 1
fi

# 2. Define Directories
SCRIPT_SRC="./src"
BIN_DIR="/usr/local/bin"
SYSTEMD_DIR="/etc/systemd/system"

# 3. Move Scripts and set Permissions
echo "Installing scripts to $BIN_DIR..."
cp "$SCRIPT_SRC"/*.sh "$BIN_DIR/"
chmod +x "$BIN_DIR"/*.sh

# 4. Move Service files
echo "Installing systemd services to $SYSTEMD_DIR..."
cp "$SCRIPT_SRC"/*.service "$SYSTEMD_DIR/"

# 5. Reload systemd daemon
echo "Reloading systemd configuration..."
systemctl daemon-reload

cat << EOF
${GREEN}Installation Successful!${NC}
-------------------------------------------------------
Next Steps:
1. Edit variables in: $BIN_DIR/zen-*.sh
2. Create your symlink: 
   ln -s /dev/shm/RAMProfileDirectory ~/.zen/yourprofile

3. Enable and start the services:
   sudo systemctl enable --now zen-restore.service
   sudo systemctl enable --now zen-autosave.service
   sudo systemctl enable --now zen-save.service
-------------------------------------------------------
EOF
