#!/usr/bin/env bash
# Provision the freshly imported Ubuntu 26.04 WSL instance for the
# 42-day AI security range programme. Run as root inside the new distro.
# All steps are idempotent and failures are recorded, not fatal.

set -uo pipefail

DISTRO_USER="ranger"
WORKDIR="/home/${DISTRO_USER}/ai-pentest"
LOG="/var/log/aisec-provision.log"
mkdir -p /var/log/aisec /home/${DISTRO_USER} "${WORKDIR}"
exec > >(tee -a "${LOG}") 2>&1

step() {
    echo
    echo "===== STEP: $1 ====="
    shift
    "$@"
    rc=$?
    echo "===== RESULT: rc=${rc} ====="
    return 0
}

echo "Provisioning started: $(date -Is)"
echo "Kernel: $(uname -a)"
echo "OS: $(. /etc/os-release && echo "${PRETTY_NAME}")"

# --- 1. Base packages -------------------------------------------------------
export DEBIAN_FRONTEND=noninteractive
step "apt-update" apt-get update -y
step "apt-install-base" apt-get install -y --no-install-recommends \
    ca-certificates curl wget git jq unzip xz-utils vim-tiny tree zstd \
    build-essential pkg-config libssl-dev libffi-dev \
    python3 python3-pip python3-venv python3-dev \
    iputils-ping net-tools openssh-client gnupg sudo htop procps

# --- 2. Dedicated non-root user ---------------------------------------------
if ! id -u "${DISTRO_USER}" >/dev/null 2>&1; then
    step "create-user" useradd -m -s /bin/bash "${DISTRO_USER}"
fi
step "add-sudo" usermod -aG sudo "${DISTRO_USER}"
echo "${DISTRO_USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${DISTRO_USER}"
chmod 0440 "/etc/sudoers.d/${DISTRO_USER}"
chown -R "${DISTRO_USER}:${DISTRO_USER}" "/home/${DISTRO_USER}"

# --- 3. Docker engine inside WSL -------------------------------------------
step "apt-install-docker" apt-get install -y --no-install-recommends docker.io docker-compose-v2
cat > /etc/wsl.conf <<'EOF'
[boot]
systemd=true
command = "service docker start"
EOF
step "docker-group" usermod -aG docker "${DISTRO_USER}"
step "docker-service-enable" systemctl enable --now docker
step "docker-version" docker version
step "docker-compose-version" docker compose version

# --- 4. Python virtual environment -----------------------------------------
step "python-venv" python3 -m venv "${WORKDIR}/.venv"
step "pip-upgrade" "${WORKDIR}/.venv/bin/pip" install --upgrade pip setuptools wheel
step "pip-core" "${WORKDIR}/.venv/bin/pip" install requests pyyaml

# --- 5. Ollama CLI (optional for week 2+) ----------------------------------
if command -v ollama >/dev/null 2>&1; then
    echo "ollama binary already installed"
else
    step "ollama-install" timeout 600 bash -c 'curl -fsSL --max-time 60 https://ollama.com/install.sh | sh'
fi
if [ ! -f /etc/systemd/system/ollama.service ]; then
    cat > /etc/systemd/system/ollama.service <<'EOF'
[Unit]
Description=Ollama Service
After=network-online.target

[Service]
ExecStart=/usr/local/bin/ollama serve
User=root
Group=root
Restart=always
RestartSec=3

[Install]
WantedBy=default.target
EOF
fi
step "ollama-service-enable" systemctl daemon-reload
step "ollama-service-start" systemctl enable --now ollama
step "ollama-check" ollama --version
step "ollama-list" ollama list

# --- 6. Workspace layout ----------------------------------------------------
mkdir -p "${WORKDIR}"/{reports/day01,payloads,lab,templates,docs,scripts,data}
chown -R "${DISTRO_USER}:${DISTRO_USER}" "${WORKDIR}"

echo
echo "Provisioning finished: $(date -Is)"
echo "Log: ${LOG}"
