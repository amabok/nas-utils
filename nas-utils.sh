#!/usr/bin/env bash
#
# NAS mounting utilities - macOS safe with lock
#

# ----------------------------
# Internal helpers
# ----------------------------

nas_load_config() {
  local CONF_FILE="$HOME/.nas-fileshare.conf"
  [ -f "$CONF_FILE" ] && . "$CONF_FILE"
}

prompt_if_empty() {
  local var_name="$1"
  local prompt="$2"
  
  eval current_value="\$$var_name"
  if [ -z "$current_value" ]; then
    printf "%s: " "$prompt"
    read value
    eval "$var_name=\"\$value\""
    export "$var_name"
  fi
}

nas_is_mounted() {
  [ -d "$NAS_MOUNT_POINT" ] && mount | grep -q "on $NAS_MOUNT_POINT "
}

# ----------------------------
# Lock helpers (directory-based)
# ----------------------------

NAS_LOCK_DIR="/tmp/nas_mount.lockdir"

acquire_nas_lock() {
  # Attempt to create lock directory
  if mkdir "$NAS_LOCK_DIR" 2>/dev/null; then
    # Lock acquired
    return 0
  else
    # Already locked; wait until released
    echo "⏳ Another mount process is running, waiting..."
    while [ -d "$NAS_LOCK_DIR" ]; do
      sleep 1
    done
    # Try again
    acquire_nas_lock
  fi
}

release_nas_lock() {
  rmdir "$NAS_LOCK_DIR" 2>/dev/null
}

# ----------------------------
# Public NAS commands
# ----------------------------

mount_nas() {
  nas_load_config

  NAS_VOLUME_NAME="${NAS_VOLUME_NAME:-$NAS_SHARE}"
  NAS_MOUNT_POINT="/Volumes/$NAS_VOLUME_NAME"
  NAS_URL="smb://${NAS_USER}@${NAS_HOST}/${NAS_SHARE}"

  # Acquire lock
  acquire_nas_lock
  trap release_nas_lock EXIT

  # If already mounted, return immediately
  if nas_is_mounted; then
    echo "✓ $NAS_VOLUME_NAME already mounted"
    return 0
  fi

  # Prompt only if variables are missing
  prompt_if_empty NAS_HOST "NAS SMB fileshare host address (e.g. raspberrypi.local)"
  prompt_if_empty NAS_USER "NAS SMB username (e.g. pi)"
  prompt_if_empty NAS_SHARE "NAS SMB fileshare name (e.g. my_precious_backups)"

  NAS_VOLUME_NAME="${NAS_VOLUME_NAME:-$NAS_SHARE}"
  NAS_MOUNT_POINT="/Volumes/$NAS_VOLUME_NAME"
  NAS_URL="smb://${NAS_USER}@${NAS_HOST}/${NAS_SHARE}"

  echo "→ Mounting $NAS_VOLUME_NAME..."
  open "$NAS_URL"

  # Wait until Finder mounts it (max 10s)
  for _ in {1..10}; do
    sleep 1
    nas_is_mounted && {
      echo "✓ Mounted successfully"
      return 0
    }
  done

  echo "❌ Mount did not appear in time"
  return 1
}

unmount_nas() {
  nas_load_config

  NAS_VOLUME_NAME="${NAS_VOLUME_NAME:-$NAS_SHARE}"
  NAS_MOUNT_POINT="/Volumes/$NAS_VOLUME_NAME"

  if mount | grep -q "on $NAS_MOUNT_POINT "; then
    echo "→ Unmounting $NAS_VOLUME_NAME..."
    diskutil unmount "$NAS_MOUNT_POINT"
  else
    echo "ℹ️ $NAS_VOLUME_NAME is not mounted"
  fi
}

nas_shell() {
  nas_load_config
  if [ -z "$NAS_HOST" ] || [ -z "$NAS_USER" ]; then
    echo "❌ NAS_HOST or NAS_USER not set in ~/.nas-fileshare.conf"
    return 1
  fi

  echo "→ Connecting to ${NAS_USER}@${NAS_HOST}..."
  ssh "${NAS_USER}@${NAS_HOST}"
}
