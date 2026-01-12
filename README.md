# Zen-RAM-profile-Sync 🚀

**Zen-RAM-profile-Sync** is a high-performance Linux automation suite designed specifically for **Zen Browser** (and other Gecko/Chromium-based browsers). By leveraging **tmpfs (RAM-disk)** technology, this tool eliminates disk I/O bottlenecks, providing a near-instantaneous browsing experience while significantly extending SSD lifespan.



## 🛠 Features
- **Zero-Latency I/O:** Moves active browser profiles to RAM (`/dev/shm`) to bypass physical disk latency.
- **Robust Data Integrity:** Employs `systemd` services and timers to handle atomic synchronization (via `rsync`) back to non-volatile storage.
- **Automated Lifecycle Management:** - **Restore on Boot:** Automatically populates RAM-disk at startup.
  - **Periodic Autosave:** Background synchronization every few minutes.
  - **Save on Shutdown:** Ensures 100% data persistence before the system powers down.
- **CachyOS & Arch Optimized:** Designed with performance-first principles for modern Linux distributions.

## 📁 Project Structure
- `src/zen-autosave.sh`: Logic for background/manual backups.
- `src/zen-restore.sh`: Logic for initial RAM-disk population.
- `src/zen-save.sh`: Logic for final session persistence.
- `src/zen-*.service`: Systemd units to manage daemon execution and dependencies.

## 🚀 Why I built this
Modern browsers are notoriously "chatty" with disk writes, causing unnecessary SSD wear and micro-stutters. I developed this to bridge the gap between high-performance hardware and OS-level file management, ensuring my browser profile is as fast as my CPU while keeping my data safe.

---

## ⚙️ Configuration (Crucial)
Before deployment, you **must** modify the directory variables in the `.sh` files to match your specific system paths:

### 1. `zen-restore.sh`
- `BACKUP_DIR`: Path to your permanent profile storage on your SSD.
- `RAM_DIR`: Your mount point in RAM (Default: `/dev/shm/ZenRAMProfile`).

### 2. `zen-autosave.sh`
- `SOURCE_DIR`: The active RAM directory.
- `MAIN_BACKUP_DIR`: Your primary rotating backup on SSD.
- `MANUAL_BACKUP_DIR`: A secondary, non-rotating backup for extra redundancy.

### 3. `zen-save.sh`
- `SOURCE_DIR`: The active RAM directory.
- `BACKUP_DIR`: The destination on SSD for final shutdown save.

---

## 🛠 Installation

### 1. Symlink Requirement
**Important:** You must symlink your browser's profile directory to your RAM directory **before** running the services.
```bash
ln -s /dev/shm/ZenRAMProfile ~/.zen/your-profile-folder
