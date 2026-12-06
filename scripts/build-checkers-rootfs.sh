#!/usr/bin/env bash
# Produces an ARM64 Strontium root-filesystem component, not a complete firmware image.
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
ROOTFS="$ROOT_DIR/dist/rootfs"
DIST="$ROOT_DIR/dist"
APP_ROOT="$DIST/strontianite"
dnf -y install e2fsprogs xz coreutils findutils shadow-utils file binutils
[[ "$(uname -m)" == "aarch64" ]] || { echo "ERROR: native AArch64 builder required" >&2; exit 2; }
[[ -d "$APP_ROOT" ]] || { echo "ERROR: downloaded Strontianite artifact directory missing: $APP_ROOT" >&2; exit 3; }
APP_BINARY="$(find "$APP_ROOT" -maxdepth 4 -type f -name strontianite -print -quit || true)"
if [[ -z "$APP_BINARY" ]]; then
  echo "ERROR: Strontianite executable not found in downloaded artifact. Contents:" >&2
  find "$APP_ROOT" -maxdepth 4 -type f -printf '%p (%m)\n' >&2 || true
  exit 3
fi
APP="$(dirname "$APP_BINARY")"
chmod 0755 "$APP_BINARY"
file "$APP_BINARY"
readelf -h "$APP_BINARY" | grep 'Machine:' | grep -q AArch64 || { echo "ERROR: Strontianite binary is not AArch64" >&2; exit 5; }
rm -rf "$ROOTFS"; mkdir -p "$ROOTFS" "$DIST"
dnf -y --installroot="$ROOTFS" --use-host-config --releasever=45 --forcearch=aarch64 \
  --setopt=install_weak_deps=False --setopt=tsflags=nodocs install \
  bash coreutils curl tar systemd systemd-udev NetworkManager sudo passwd shadow-utils util-linux dbus-broker polkit \
  labwc playerctl xorg-x11-server-Xwayland mpv-libs xdg-desktop-portal xdg-desktop-portal-gtk \
  breeze-cursor-theme foot epiphany flatpak mate-polkit dejavu-sans-mono-fonts papirus-icon-theme \
  glycin-loaders bubblewrap upower wlrctl gtk3 libsecret libstdc++ glib2 mesa-dri-drivers libinput
mkdir -p "$ROOTFS/opt/strontianite/bundle"
cp -a "$APP/." "$ROOTFS/opt/strontianite/bundle/"
chmod 0755 "$ROOTFS/opt/strontianite/bundle/strontianite"
cat > "$ROOTFS/etc/os-release" <<'EOF'
NAME="Strontium Linux"
VERSION="1 (One) – Echo Show 5 checkers ARM64"
RELEASE_TYPE=development
ID=strontium
VERSION_ID=1
PRETTY_NAME="Strontium Linux 1 (One) – Echo Show 5 checkers ARM64"
ID_LIKE=fedora
DEFAULT_HOSTNAME="strontium-checkers"
HOME_URL="https://strontium.ingstudios.dev"
DOCUMENTATION_URL="https://strontium.ingstudios.dev/docs"
SUPPORT_URL="https://github.com/Schnecke2007/Echo-Show-SS-OS"
EOF
printf '%s\n' strontium-checkers > "$ROOTFS/etc/hostname"
cat > "$ROOTFS/etc/hosts" <<'EOF'
127.0.0.1 localhost localhost.localdomain
127.0.1.1 strontium-checkers
::1 localhost localhost.localdomain
EOF
: > "$ROOTFS/etc/machine-id"
for group in wheel users video render audio input; do\n  grep -q "^$group:" "$ROOTFS/etc/group" || groupadd --root "$ROOTFS" "$group"\ndone\nuseradd --root "$ROOTFS" --create-home --shell /bin/bash --groups wheel,users,video,render,audio,input strontium
passwd --root "$ROOTFS" --lock strontium
passwd --root "$ROOTFS" --lock root
mkdir -p "$ROOTFS/etc/xdg/labwc" "$ROOTFS/etc/systemd/system/multi-user.target.wants"
cat > "$ROOTFS/etc/xdg/labwc/autostart" <<'EOF'
#!/bin/sh
/usr/libexec/polkit-mate-authentication-agent-1 &
/opt/strontianite/bundle/strontianite &
EOF
cat > "$ROOTFS/etc/xdg/labwc/environment" <<'EOF'
XCURSOR_THEME=Breeze_Light
XCURSOR_SIZE=24
EOF
cat > "$ROOTFS/etc/xdg/labwc/rc.xml" <<'EOF'
<?xml version="1.0"?>
<labwc_config><windowRules><windowRule identifier="dev.ingstudios.strontianite"><serverDecoration>no</serverDecoration><action name="ToggleFullscreen"/></windowRule></windowRules></labwc_config>
EOF
cat > "$ROOTFS/etc/systemd/system/strontianite-labwc.service" <<'EOF'
[Unit]
Description=Start Strontianite shell
After=local-fs.target systemd-user-sessions.service systemd-logind.service getty@tty1.service
Conflicts=getty@tty1.service
[Service]
Type=simple
User=strontium
PAMName=login
ExecStart=/usr/bin/setpriv --inh-caps=-wake_alarm --ambient-caps=-wake_alarm /usr/bin/labwc
StandardInput=tty-fail
StandardOutput=journal
StandardError=journal
TTYPath=/dev/tty1
TTYReset=yes
TTYVHangup=yes
TTYVTDisallocate=yes
UtmpIdentifier=tty1
UtmpMode=user
Restart=always
RestartSec=2s
[Install]
WantedBy=multi-user.target
EOF
cat > "$ROOTFS/etc/systemd/system/add-flathub.service" <<'EOF'
[Unit]
Description=Add Flathub repo
After=network-online.target
Wants=network-online.target
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
[Install]
WantedBy=multi-user.target
EOF
ln -sf /usr/lib/systemd/system/NetworkManager.service "$ROOTFS/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sf /etc/systemd/system/strontianite-labwc.service "$ROOTFS/etc/systemd/system/multi-user.target.wants/strontianite-labwc.service"
ln -sf /etc/systemd/system/add-flathub.service "$ROOTFS/etc/systemd/system/multi-user.target.wants/add-flathub.service"
rm -rf "$ROOTFS/var/cache/dnf" "$ROOTFS/var/log/"*
mkdir -p "$ROOTFS/var/log"; : > "$ROOTFS/etc/machine-id"
USED="$(du -sb "$ROOTFS" | awk '{print $1}')"
SIZE=$(( ((USED * 145 / 100 + 1073741823) / 1073741824) * 1073741824 ))
(( SIZE < 2147483648 )) && SIZE=2147483648
(( SIZE > 6442450944 )) && { echo "ERROR: rootfs exceeds 6 GiB limit" >&2; exit 4; }
IMG="$DIST/strontium-checkers-rootfs.ext4"
truncate -s "$SIZE" "$IMG"
mkfs.ext4 -F -L STRONTIUM_ROOTFS -d "$ROOTFS" "$IMG"
e2fsck -fn "$IMG"
xz -T0 -6 -f "$IMG"
cat > "$DIST/BUILD-INFO.txt" <<'EOF'
Strontium Linux Home – Echo Show 5 (checkers) ARM64 rootfs
Package base: official Strontium Linux Core blueprint-home.toml
Target userspace: AArch64 / Fedora 45
Filesystem: ext4, compressed with xz
This is a root-filesystem partition component only, not a complete device image.
No Echo bootloader, boot image, kernel, device tree, recovery, vendor firmware,
partition table or verified flash procedure is included. Do not flash as a full-disk image.
EOF
(cd "$DIST" && sha256sum strontium-checkers-rootfs.ext4.xz BUILD-INFO.txt > SHA256SUMS)
ls -lh "$DIST"/strontium-checkers-rootfs.ext4.xz "$DIST"/BUILD-INFO.txt "$DIST"/SHA256SUMS
