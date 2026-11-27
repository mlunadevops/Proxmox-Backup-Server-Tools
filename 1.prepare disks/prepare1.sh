#!/bin/bash
set -e # Exit immediately if a command fails

# --- 1. DETECT SYSTEM DISK (Supports LVM, MDRAID & standard partitions) ---
ROOT_SRC=$(findmnt -nvo SOURCE /)
SYSTEM_DISKS=$(lsblk -no PKNAME "$ROOT_SRC" 2>/dev/null)

# If LVM or RAID, climb one more level to get the underlying physical disk(s)
if [[ -n "$SYSTEM_DISKS" ]]; then
    PARENT_DISKS=$(for d in $SYSTEM_DISKS; do lsblk -no PKNAME "/dev/$d" 2>/dev/null; done | sort -u)
    [[ -n "$PARENT_DISKS" ]] && SYSTEM_DISKS="$PARENT_DISKS"
fi

# --- 2. DISPLAY DISK INFO ---
echo "----------------------------------------------------------"
echo "Current Disk Configuration:"
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS
echo "----------------------------------------------------------"
echo "SYSTEM WARNING: OS physical disk(s): ${SYSTEM_DISKS:-unknown}"
echo "----------------------------------------------------------"

# --- 3. INTERACTIVE USER VARIABLES ---
read -p "Enter notification email: " EMAIL
read -p "Enter FIRST disk (e.g., sdb): " DISK_A_RAW
read -p "Enter SECOND disk for Mirror (Leave empty for Single): " DISK_B_RAW
read -p "Enter ZFS Pool name: " POOL_NAME

# --- 4. SAFETY & LOGIC CHECKS ---
# Remove /dev/ prefix if user added it manually
DISK_A_RAW=${DISK_A_RAW#/dev/}
DISK_B_RAW=${DISK_B_RAW#/dev/}

for sys_disk in $SYSTEM_DISKS; do
    if [[ "$DISK_A_RAW" == "$sys_disk" || "$DISK_B_RAW" == "$sys_disk" ]]; then
        echo "ERROR: Safety Stop! You cannot use the system disk ($sys_disk)."
        exit 1
    fi
done

if [[ ! -b "/dev/$DISK_A_RAW" ]]; then
    echo "ERROR: Device /dev/$DISK_A_RAW does not exist."
    exit 1
fi

if [[ -z "$DISK_B_RAW" ]]; then
    MODE="SINGLE"
    DISK_A="/dev/$DISK_A_RAW"
    echo "Mode: SINGLE DISK on $DISK_A"
else
    if [[ ! -b "/dev/$DISK_B_RAW" ]]; then
        echo "ERROR: Device /dev/$DISK_B_RAW does not exist."
        exit 1
    fi
    if [[ "$DISK_A_RAW" == "$DISK_B_RAW" ]]; then
        echo "ERROR: Cannot mirror a disk to itself."
        exit 1
    fi
    MODE="MIRROR"
    DISK_A="/dev/$DISK_A_RAW"
    DISK_B="/dev/$DISK_B_RAW"
    echo "Mode: ZFS MIRROR on $DISK_A and $DISK_B"
fi

# --- 5. FINAL CONFIRMATION ---
read -p "PROCEED WITH WIPING DATA? (y/N): " CONFIRM
case "$CONFIRM" in
    [yY][eE][sS]|[yY]) 
        echo "Starting deployment..."
        ;;
    *)
        echo "Aborted by user."
        exit 1
        ;;
esac

# --- 6. APPLY CONFIGURATION ---
echo "Updating root email to $EMAIL..."
proxmox-backup-manager user update root@pam --email "$EMAIL"

echo "Wiping signatures..."
wipefs -a "$DISK_A"
[[ "$MODE" == "MIRROR" ]] && wipefs -a "$DISK_B"

echo "Creating ZFS Pool..."
if [[ "$MODE" == "MIRROR" ]]; then
    zpool create -f -o ashift=12 "$POOL_NAME" mirror "$DISK_A" "$DISK_B"
else
    zpool create -f -o ashift=12 "$POOL_NAME" "$DISK_A"
fi

# Optimization for Backup Workloads
zfs set compression=lz4 "$POOL_NAME"
zfs set atime=off "$POOL_NAME"
zfs set xattr=sa "$POOL_NAME"

echo "Registering PBS Datastore..."
proxmox-backup-manager datastore create "$POOL_NAME" "/$POOL_NAME"

# --- 7. VERIFICATION ---
echo "----------------------------------------------------------"
echo "VERIFYING DEPLOYMENT..."
zpool list -v "$POOL_NAME"
df -h "/$POOL_NAME"
echo "----------------------------------------------------------"
echo "Setup Complete!"
