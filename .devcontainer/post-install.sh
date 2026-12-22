#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update

# KDE over VNC needs the X11 session (gone in Plasma 6.8)
if [[ "$(apt-cache policy plasma-session-x11)" != *"Candidate: "[0-9]* ]]; then
  echo "ERROR: no Plasma X11 session in this Kali release; KDE cannot run on VNC." >&2
  exit 1
fi

apt-get install -y kali-desktop-kde plasma-session-x11 kwin-x11 \
  dbus dbus-x11 xfonts-base tigervnc-standalone-server tigervnc-tools \
  novnc websockify xrdp
# keep upgrades from replacing the X11-capable Plasma
apt-mark hold plasma-workspace plasma-session-x11 kwin-x11

# password (VNC uses max 8 chars)
mkdir -p ~/.vnc && chmod 700 ~/.vnc
PASS="${DESKTOP_PASS:-$(od -An -N4 -tx1 /dev/urandom | tr -d ' \n')}"
PASS="${PASS:0:8}"
( umask 077
  printf '%s\n' "$PASS" > ~/.vnc/pass.txt
  printf '%s\n' "$PASS" | tigervncpasswd -f > ~/.vnc/passwd )

# KDE tweaks for a GPU-less container
kwriteconfig6 --file kwinrc --group Compositing --key Enabled false
kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock false
kwriteconfig6 --file baloofilerc --group "Basic Settings" --key Indexing-Enabled false
kwriteconfig6 --file startkderc --group General --key systemdBoot false

# xrdp -> same display as VNC
cp -n /etc/xrdp/xrdp.ini /etc/xrdp/xrdp.ini.orig
awk 'BEGIN{k=1} /^\[/{k=/^\[(Globals|Logging|LoggingPerLogger|Channels)\]/} k' \
  /etc/xrdp/xrdp.ini.orig | sed 's/^;\?autorun=.*/autorun=desk/' > /etc/xrdp/xrdp.ini
cat >> /etc/xrdp/xrdp.ini <<'INI'

[desk]
name=Kali KDE (root)
lib=libvnc.so
ip=127.0.0.1
port=5901
username=na
password=ask
INI
usermod -aG ssl-cert xrdp
ln -sf vnc.html /usr/share/novnc/index.html
