#!/bin/sh
# Download a file from the first argument (URL) into /tmp
# Usage: import_cloud_image.sh <download-url>

URL="$1"
TARGET_FILENAME="$2"
# If provided, use the 7th argument as TMP_DIR so the caller can control where to write
TMP_DIR="${6:-/tmp}"

if [ -z "$URL" ]; then
  echo "Usage: $0 <download-url> [target-filename]" >&2
  exit 2
fi

# Use provided target filename for deterministic naming, otherwise derive from URL
if [ -n "$TARGET_FILENAME" ]; then
  FNAME="$TARGET_FILENAME"
else
  FNAME=$(basename "$URL")
fi

DEST="$TMP_DIR/$FNAME"

echo "Downloading $URL to $DEST"

# Ensure tmp dir exists
mkdir -p "$TMP_DIR" || { echo "failed to create dir $TMP_DIR" >&2; exit 1; }

# If the destination file already exists, remove it to ensure a fresh download
if [ -f "$DEST" ]; then
  echo "Removing existing file $DEST"
  rm -f -- "$DEST" || { echo "failed to remove $DEST" >&2; exit 1; }
fi

# Use wget to download the file; exit with non-zero on failure
wget -q -O "$DEST" "$URL" || { echo "wget failed" >&2; exit 1; }
echo "Downloaded $DEST"

# If additional args are provided, perform qm importdisk and attach to the VM.
# Args: <url> [target-filename] [vmid] [dst_storage] [node]
VMID="$3"
DST_STORAGE="$4"
NODE="$5"

if [ -n "$VMID" ] && [ -n "$DST_STORAGE" ] && [ -n "$NODE" ]; then
  echo "Importing $DEST into Proxmox storage '$DST_STORAGE' on node '$NODE' for VMID $VMID"

  # Ensure qm importdisk exists on the host (part of Proxmox)
  if ! command -v qm >/dev/null 2>&1; then
    echo "qm command not found; cannot import disk" >&2
    exit 1
  fi

  # Use the download datastore path if provided (some setups use 'local' path)
  # For importdisk we give the local file path; the file is already in TMP

  # Run qm importdisk. This will create a volume in the DST_STORAGE (e.g., local-lvm)
  # Note: when executed on the Proxmox node itself, the --node option is unnecessary
  # and may be rejected by certain proxmox versions/builds. Run importdisk without it.
  qm importdisk "$VMID" "$DEST" "$DST_STORAGE" || { echo "qm importdisk failed" >&2; exit 1; }

  # After import, find the new volume name via pvesm or proxmox tools
  VOLID="$(pvesm list "$DST_STORAGE" --output-format=json 2>/dev/null | grep -m1 -oP '^[^ ]+' || true)"
  # As fallback, attempt to derive volid from qm or ls - assume 'vm-${VMID}-disk-0' for local-lvm
  if [ -z "$VOLID" ]; then
    VOLID="vm-${VMID}-disk-0"
  fi

  echo "Attaching imported disk ($VOLID) to VM $VMID as scsi0"
  qm set "$VMID" --scsihw virtio-scsi-pci --scsi0 "$DST_STORAGE:$VOLID" || { echo "qm set failed" >&2; exit 1; }
  echo "Disk attached to VM $VMID"
fi
