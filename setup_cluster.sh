#!/bin/bash

# Pi cluster node IPs
NODES=(
  10.0.0.114
  10.0.0.116
  10.0.0.124
  10.0.0.144
  # 10.0.0.172 not working rn
  10.0.0.175
  10.0.0.180
  10.0.0.187
  10.0.0.191
  10.0.0.192
)

USER="hpcslug"
PASS="notslow"

for NODE in "${NODES[@]}"; do
  echo "========== Configuring $NODE =========="
sshpass -p "$PASS" ssh -o StrictHostKeyChecking=no "$USER@$NODE" bash << EOF
    set -e

    echo "[1/5] Fixing default route..."
    echo '$PASS' | sudo -S ip route del default via 10.0.0.1 dev eth0 2>/dev/null || echo "Route not present, skipping."

    echo "[2/5] Running apt update..."
    echo '$PASS' | sudo -S apt update -y

    echo "[3/5] Running apt upgrade..."
    echo '$PASS' | sudo -S DEBIAN_FRONTEND=noninteractive apt upgrade -y

    echo "[4/5] Installing Incus via Zabbly repo..."
    echo '$PASS' | sudo -S apt install -y curl gpg
    (echo "YOUR_PASSWORD"; curl -fsSL https://pkgs.zabbly.com/key.asc) | sudo -S gpg --yes --dearmor -o /etc/apt/keyrings/zabbly.gpg
    echo '$PASS' | sudo -S bash -c 'cat > /etc/apt/sources.list.d/zabbly-incus-stable.sources <<SOURCES
Enabled: yes
Types: deb
URIs: https://pkgs.zabbly.com/incus/stable
Suites: \$(. /etc/os-release && echo \$VERSION_CODENAME)
Components: main
Architectures: \$(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/zabbly.gpg
SOURCES'
    echo '$PASS' | sudo -S apt update -y
    echo '$PASS' | sudo -S apt install -y incus

    echo "[5/5] Done on \$(hostname)!"
EOF

  if [ $? -eq 0 ]; then
    echo "✅ $NODE complete"
  else
    echo "❌ $NODE FAILED"
  fi
done
