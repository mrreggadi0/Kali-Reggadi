#!/data/data/com.termux/files/usr/bin/bash
# Kali-Reggadi v1.0 - By mrreggadi0
# Base installer for Termux, without Android root.
set -Eeuo pipefail

RED='\033[1;31m'
BLACK='\033[0;30m'
RESET='\033[0m'
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
INSTALL_DIR="${HOME}/kali-reggadi"
ROOTFS="${INSTALL_DIR}/rootfs"
ARCHIVE="${INSTALL_DIR}/kali-nethunter-rootfs-minimal-arm64.tar.xz"
STARTER="${HOME}/start-kali-reggadi.sh"
ROOTFS_URL="https://kali.download/nethunter-images/current/rootfs/kali-nethunter-rootfs-minimal-arm64.tar.xz"
SUMS_URL="https://kali.download/nethunter-images/current/rootfs/SHA256SUMS"

banner() {
  printf '%b\n' "${RED}============================================${RESET}"
  printf '%b\n' "${RED}       KALI-REGGADI v1.0${RESET}"
  printf '%b\n' "${BLACK}       By mrreggadi0${RESET}"
  printf '%b\n' "${RED}============================================${RESET}"
}

fail() { printf '%b\n' "${RED}Erreur : $*${RESET}" >&2; exit 1; }

require_termux() {
  [ "${PREFIX}" != "/usr" ] || fail "Lancez ce script dans Termux, pas dans une distribution déjà démarrée."
  command -v proot >/dev/null 2>&1 || fail "proot est requis. Exécutez : pkg install proot wget openssl-tool -y"
  command -v wget >/dev/null 2>&1 || fail "wget est requis. Exécutez : pkg install proot wget openssl-tool -y"
}

verify_archive() {
  local expected actual
  expected="$(awk '$2 ~ /(^|\/)kali-nethunter-rootfs-minimal-arm64\.tar\.xz$/ {print $1; exit}' "${INSTALL_DIR}/SHA256SUMS" || true)"
  [ -n "${expected}" ] || fail "Impossible de trouver la somme SHA256 du rootfs."
  actual="$(sha256sum "${ARCHIVE}" | awk '{print $1}')"
  [ "${actual}" = "${expected}" ] || fail "La vérification SHA256 a échoué. Supprimez l’archive et réessayez."
}

configure_rootfs() {
  proot --link2symlink -0 -r "${ROOTFS}" -b /dev -b /proc -b /sys \
    -b "${PREFIX}/tmp:/tmp" -w /root \
    /usr/bin/env -i HOME=/root TERM="${TERM:-xterm-256color}" PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    /bin/bash -c '
      set -e
      export DEBIAN_FRONTEND=noninteractive
      mkdir -p /etc/apt/apt.conf.d /etc/profile.d /home/reggadi
      printf "#!/bin/sh\nexit 101\n" > /usr/sbin/policy-rc.d
      chmod 755 /usr/sbin/policy-rc.d
      if ! id reggadi >/dev/null 2>&1; then
        useradd -m -s /bin/bash -U reggadi
      fi
      printf "reggadi:reggadi\n" | chpasswd
      printf "kali-reggadi\n" > /etc/hostname
      printf "127.0.0.1 localhost\n127.0.1.1 kali-reggadi\n" > /etc/hosts
      cat > /etc/motd <<"MOTD"
============================================
 Welcome to Kali-Reggadi by mrreggadi0
 Hostname: kali-reggadi
 Legal cybersecurity learning only.
============================================
MOTD
      cat > /etc/profile.d/kali-reggadi.sh <<"PROFILE"
#!/bin/sh
RED="$(printf "\\033[1;31m")"
RESET="$(printf "\\033[0m")"
printf "%b\\n" "${RED}Kali-Reggadi v1.0 - By mrreggadi0${RESET}"
PROFILE
      chmod 755 /etc/profile.d/kali-reggadi.sh
      chown -R reggadi:reggadi /home/reggadi
      rm -f /usr/sbin/policy-rc.d
    '
}

create_starter() {
  cat > "${STARTER}" <<'STARTER'
#!/data/data/com.termux/files/usr/bin/bash
# Kali-Reggadi v1.0 - By mrreggadi0
set -Eeuo pipefail
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
ROOTFS="${HOME}/kali-reggadi/rootfs"
[ -d "${ROOTFS}" ] || { echo "Rootfs introuvable : ${ROOTFS}" >&2; exit 1; }

# Start a Termux PulseAudio daemon when available.
if command -v pulseaudio >/dev/null 2>&1; then
  pulseaudio --start --exit-idle-time=-1 >/dev/null 2>&1 || true
fi

printf '\033[1;31mKali-Reggadi v1.0 - By mrreggadi0\033[0m\n'
exec proot --link2symlink -0 -r "${ROOTFS}" \
  -b /dev -b /proc -b /sys \
  -b "${PREFIX}/tmp:/tmp" \
  -b "${HOME}:/host-home" \
  -b /sdcard -b /storage \
  -w /home/reggadi \
  /usr/bin/env -i HOME=/home/reggadi USER=reggadi LOGNAME=reggadi \
  TERM="${TERM:-xterm-256color}" LANG="${LANG:-C.UTF-8}" \
  PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
  PULSE_SERVER=unix:/tmp/pulse/native \
  /bin/bash --login
STARTER
  chmod 700 "${STARTER}"
}

main() {
  banner
  require_termux
  mkdir -p "${INSTALL_DIR}"
  if [ ! -d "${ROOTFS}/etc" ]; then
    printf '%b\n' "${RED}Téléchargement du rootfs Kali ARM64 officiel...${RESET}"
    wget -c -O "${ARCHIVE}" "${ROOTFS_URL}"
    wget -q -O "${INSTALL_DIR}/SHA256SUMS" "${SUMS_URL}"
    verify_archive
    mkdir -p "${ROOTFS}"
    printf '%b\n' "${RED}Extraction avec proot...${RESET}"
    proot --link2symlink -0 tar -xJf "${ARCHIVE}" -C "${ROOTFS}"
    rm -f "${ARCHIVE}" "${INSTALL_DIR}/SHA256SUMS"
  fi
  configure_rootfs
  create_starter
  printf '%b\n' "${RED}Installation terminée.${RESET}"
  printf 'Démarrer Kali-Reggadi : %s\n' "${STARTER}"
  printf 'Commande : bash ~/start-kali-reggadi.sh\n'
}

main "$@"
