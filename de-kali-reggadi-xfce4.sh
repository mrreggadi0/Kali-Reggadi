#!/bin/bash
# Kali-Reggadi v1.0 - By mrreggadi0
# XFCE4 + TigerVNC installer for the rootless Kali-Reggadi environment.
set -Eeuo pipefail

RED='\033[1;31m'
RESET='\033[0m'
VNC_USER="reggadi"
VNC_HOME="/home/${VNC_USER}"
VNC_DIR="${VNC_HOME}/.vnc"

[ "$(id -u)" -eq 0 ] || { echo "Lancez ce script dans Kali-Reggadi avec bash en mode root proot." >&2; exit 1; }
command -v apt-get >/dev/null 2>&1 || { echo "Ce script doit être exécuté à l’intérieur de Kali-Reggadi." >&2; exit 1; }
id "${VNC_USER}" >/dev/null 2>&1 || useradd -m -s /bin/bash -U "${VNC_USER}"

printf '%b\n' "${RED}Kali-Reggadi v1.0 - Installation XFCE4 + VNC${RESET}"
export DEBIAN_FRONTEND=noninteractive
printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d
chmod 755 /usr/sbin/policy-rc.d
apt-get update
apt-get install -y xfce4 xfce4-goodies tigervnc-standalone-server dbus-x11 pulseaudio
rm -f /usr/sbin/policy-rc.d

mkdir -p "${VNC_DIR}"
chown -R "${VNC_USER}:${VNC_USER}" "${VNC_DIR}"
chmod 700 "${VNC_DIR}"

# The requested password is stored in TigerVNC's protected hash file.
runuser -u "${VNC_USER}" -- sh -c "printf 'reggadi\nreggadi\nn\n' | vncpasswd '${VNC_DIR}/passwd'"
chmod 600 "${VNC_DIR}/passwd"

cat > "${VNC_DIR}/xstartup" <<'XSTARTUP'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
export XDG_CURRENT_DESKTOP=XFCE
export XDG_SESSION_DESKTOP=xfce
export XDG_CONFIG_DIRS=/etc/xdg/xdg-xfce:/etc/xdg
export XDG_DATA_DIRS=/usr/share/xfce4:/usr/local/share:/usr/share
exec dbus-launch --exit-with-session startxfce4
XSTARTUP
chmod 755 "${VNC_DIR}/xstartup"
chown "${VNC_USER}:${VNC_USER}" "${VNC_DIR}/xstartup"

cat > /usr/local/bin/vncserver-start <<'START'
#!/bin/bash
set -e
if vncserver -list 2>/dev/null | grep -q ':1'; then
  echo 'VNC est déjà démarré sur display :1.'
  exit 0
fi
mkdir -p "$HOME/.vnc"
vncserver :1 -geometry 1280x720 -depth 24 -localhost yes
printf 'XFCE4 VNC démarré : localhost:1 (port 5901)\n'
printf 'Dans VNC Viewer, utilisez localhost:1 ou localhost:5901.\n'
START

cat > /usr/local/bin/vncserver-stop <<'STOP'
#!/bin/bash
set -e
vncserver -kill :1 2>/dev/null || true
printf 'XFCE4 VNC arrêté.\n'
STOP
chmod 755 /usr/local/bin/vncserver-start /usr/local/bin/vncserver-stop

cat > /usr/local/bin/kali-reggadi-gui <<'GUI'
#!/bin/bash
exec vncserver-start
GUI
chmod 755 /usr/local/bin/kali-reggadi-gui

chown -R "${VNC_USER}:${VNC_USER}" "${VNC_HOME}"
cat > "${VNC_HOME}/.bashrc" <<'BASHRC'
# Kali-Reggadi v1.0 - By mrreggadi0
if [ -n "${PS1:-}" ]; then
  printf '\033[1;31mKali-Reggadi v1.0 - By mrreggadi0\033[0m\n'
fi
BASHRC
chown "${VNC_USER}:${VNC_USER}" "${VNC_HOME}/.bashrc"

printf '%b\n' "${RED}GUI installée.${RESET}"
printf 'Démarrer : vncserver-start\n'
printf 'Arrêter  : vncserver-stop\n'
printf 'Adresse  : localhost:1 (port 5901), résolution 1280x720\n'
printf 'Mot de passe VNC : reggadi\n'
