#!/bin/bash
# ldm-raid — only for the Linux Mint desktop with the 2x HDD Windows dynamic-disk
# mirror (RAID 1). Assembles it at boot and mounts it via ntfs-3g.
# Skipped everywhere else (macOS, other Linux machines).
[ "$(uname -s)" = "Linux" ] || exit 0
# /etc/machine-id is unique per Linux install; regenerate check value with `cat /etc/machine-id`.
[ "$(cat /etc/machine-id 2>/dev/null)" = "1bd6cb0c7eb44b588306016074fb84e0" ] || exit 0
cd "$(dirname "$0")" || exit 1

lsblk -no PARTTYPENAME 2>/dev/null | grep -q 'Microsoft LDM data' || exit 0

command -v ldmtool >/dev/null || sudo apt-get install -y ldmtool

sudo install -Dm644 ldmtool.service /etc/systemd/system/ldmtool.service
sudo install -Dm644 90-ldm-raid-hide-members.rules /etc/udev/rules.d/90-ldm-raid-hide-members.rules
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=block --action=change
sudo systemctl daemon-reload
sudo systemctl enable --now ldmtool.service

# Mount by /dev/mapper path, NOT by UUID: the per-disk ldm_part devices carry the
# same NTFS UUID, so a UUID mount could grab a single member and bypass the mirror.
DEV=$(ls /dev/mapper/ldm_vol_* 2>/dev/null | head -1)
[ -n "$DEV" ] || { echo "ldm-raid: no ldm_vol_* device found" >&2; exit 1; }
MNT=/mnt/data
OPTS="uid=$(id -u),gid=$(id -g),umask=022,windows_names,nofail,x-systemd.requires=ldmtool.service,x-systemd.device-timeout=10s,x-gvfs-show,x-gvfs-name=Data"

sudo mkdir -p "$MNT"
if ! grep -q "^$DEV " /etc/fstab; then
  echo "$DEV $MNT ntfs-3g $OPTS 0 0" | sudo tee -a /etc/fstab >/dev/null
  sudo systemctl daemon-reload
fi
mountpoint -q "$MNT" || sudo mount "$MNT"
