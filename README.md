# NAS Fileshare Util (macOS)
A small, Finder-native, non-cringe way to mount SMB NAS shares on macOS with assorted shell utils.

## Features
- Finder-visible SMB mounts
- Keychain-based authentication
- Idempotent mount/unmount commands
- Auto-remount on login and network changes
- No sudo
- No polling
- Clean uninstall

## Installation
Open a terminal window and run:
```bash
./setup.sh
```

Then edit  ```bash ~/.nas-fileshare.conf```

## Commands
The available commandss are the following
``` bash
mount_nas
unmount_nas

nas_agent_start
nas_agent_stop
nas_agent_status
```

##  How it works
- Uses open smb:// so Finder owns the mount
- Uses a LaunchAgent for reconnect-on-login/network-change
- Keeps all logic in user space
- Shell config only sources files (no duplication)

## Uninstall
```bash
./uninstall.sh
```