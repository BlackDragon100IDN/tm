#!/bin/bash
set -e

echo "===================================="
echo " TraffMonetizer Installer (FULL)"
echo "===================================="

if [ "$EUID" -ne 0 ]; then
  echo "❌ Jalankan dengan sudo ./install.sh"
  exit 1
fi

read -p "👉 Masukkan TOKEN TraffMonetizer: " TOKEN
[ -z "$TOKEN" ] && { echo "❌ Token kosong"; exit 1; }

DEVICE_NAME=$(hostname)

apt update
apt install -y ca-certificates curl gnupg lsb-release docker.io docker-compose

mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=arm64 signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian bookworm stable" \
> /etc/apt/sources.list.d/docker.list

apt update
systemctl enable docker
systemctl start docker

docker rm -f tm 2>/dev/null || true

docker run -d \
  --restart unless-stopped \
  --network host \
  --name tm \
  traffmonetizer/cli_v2:arm64v8 \
  start accept \
  --token "$TOKEN" \
  --device-name "$DEVICE_NAME"

docker ps -a

