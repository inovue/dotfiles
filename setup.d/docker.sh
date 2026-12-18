#!/usr/bin/env bash
# Docker Engine from Docker's apt repository, following the official steps:
#   https://docs.docker.com/engine/install/ubuntu/
#   https://docs.docker.com/engine/install/linux-postinstall/
set -euo pipefail
# shellcheck source=setup.d/_ui.sh
. "$ROOT/setup.d/_ui.sh"

# Docker says not to install Engine in a WSL distro that Desktop integrates with.
if grep -qi microsoft /proc/sys/kernel/osrelease; then
  for path in /mnt/wsl/docker-desktop "/mnt/c/Program Files/Docker/Docker/Docker Desktop.exe"; do
    if [[ -e "$path" ]]; then
      echo "Docker Desktop provides Docker here; nothing to install."
      echo "If \`docker\` is missing: Docker Desktop > Settings > Resources > WSL Integration."
      exit 0
    fi
  done
fi

installed() { [[ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" == installed ]]; }
export DEBIAN_FRONTEND=noninteractive
apt_get() { sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=120 "$@"; }

# Images and volumes in /var/lib/docker survive, but running containers stop.
conflicts=()
for p in docker.io docker-compose docker-compose-v2 docker-doc docker-buildx podman-docker containerd runc; do
  if installed "$p"; then conflicts+=("$p"); fi
done
if [[ ${#conflicts[@]} -gt 0 ]]; then apt_get remove -y "${conflicts[@]}"; fi

packages=(docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin)
missing=()
for p in "${packages[@]}"; do
  if ! installed "$p"; then missing+=("$p"); fi
done

if [[ ${#missing[@]} -gt 0 ]]; then
  # shellcheck source=/dev/null
  . /etc/os-release
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<REPO
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME:-$VERSION_CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
REPO
  apt_get update
  apt_get install -y "${packages[@]}"
fi

# `local` rotates logs; the default json-file driver grows without limit.
# An existing daemon.json is never overwritten.
if [[ ! -e /etc/docker/daemon.json ]]; then
  sudo install -m 0755 -d /etc/docker
  echo '{ "log-driver": "local" }' | sudo tee /etc/docker/daemon.json >/dev/null
  restart=1
fi
sudo systemctl enable --now containerd docker
if [[ -n "${restart:-}" ]]; then sudo systemctl restart docker; fi

# Root-equivalent: every process of this user, coding agents included, can
# control the daemon. DOCKER_GROUP=0 keeps requiring sudo.
user="$(id -un)"
if [[ "${DOCKER_GROUP:-1}" == 1 ]] && ! id -nG "$user" | grep -qw docker; then
  sudo usermod -aG docker "$user"
  echo "Added $user to the docker group; log in again to use docker without sudo."
  setup_note "Log in again to use docker without sudo"
fi
docker --version
