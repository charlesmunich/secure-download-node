#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

pwd

echo 'Beginning deployment'

source .env
: "${SSH_DEST:?Set SSH_DEST in .env}"
: "${SSH_KEY:?Set SSH_KEY in .env}"

if [[ -z "$SSH_KEY" ]]; then
    echo 'SSH_KEY file does not exist'
    exit 1
fi

for file in compose.yaml vpn.conf qBittorrent.conf; do
    if [[ ! -f "$file" ]]; then 
        echo "Missing $file"
        exit 1
    fi
done

ssh -i "$SSH_KEY" "$SSH_DEST" 'mkdir -p ~/torrent/config/qBittorrent ~/torrent/downloads/finished ~/torrent/downloads/incomplete'
echo 'Directories present'

scp -i "$SSH_KEY" ./compose.yaml "${SSH_DEST}:~/torrent/compose.yaml"
scp -i "$SSH_KEY" ./vpn.conf "${SSH_DEST}:~/torrent/wg0.conf"
scp -i "$SSH_KEY" ./qBittorrent.conf "${SSH_DEST}:~/torrent/config/qBittorrent/qBittorrent.conf"
echo 'Files transferred'

ssh -t -i "$SSH_KEY" "$SSH_DEST" 'cd ~/torrent && chmod 600 wg0.conf && sudo docker compose config --quiet && sudo docker compose up -d --force-recreate gluetun qbittorrent && sudo docker compose ps'
echo 'Success'
