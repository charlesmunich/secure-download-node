#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

echo 'Beginning deployment'

source .env
: "${SSH_DEST:?Set SSH_DEST in .env}"
: "${SSH_KEY:?Set SSH_KEY in .env}"

validation_errors=0

if [[ -z "$SSH_KEY" ]]; then
    echo 'SSH_KEY file does not exist'
    ((++validation_errors))
fi

for file in compose.yaml vpn.conf qBittorrent.conf; do
    if [[ ! -f "$file" ]]; then 
        echo "Missing $file"
        ((++validation_errors))
    fi
done

if ((validation_errors > 0)); then
    exit 1;
fi

# Explicitly stop to avoid qBittorrent.conf from being overwritten
ssh -t -i "$SSH_KEY" "$SSH_DEST" 'if [ -f ~/torrent/compose.yaml ]; then cd ~/torrent && sudo docker compose rm --stop --force; fi'
echo 'Containers deleted'

ssh -i "$SSH_KEY" "$SSH_DEST" 'mkdir -p ~/torrent/config/qBittorrent ~/torrent/downloads/finished ~/torrent/downloads/incomplete'
echo 'Directories present'

scp -i "$SSH_KEY" ./compose.yaml "${SSH_DEST}:~/torrent/compose.yaml"
scp -i "$SSH_KEY" ./vpn.conf "${SSH_DEST}:~/torrent/wg0.conf"
scp -i "$SSH_KEY" ./qBittorrent.conf "${SSH_DEST}:~/torrent/config/qBittorrent/qBittorrent.conf"
echo 'Files transferred'

echo 'Containers starting'
ssh -t -i "$SSH_KEY" "$SSH_DEST" 'cd ~/torrent && chmod 600 wg0.conf && sudo docker compose config --quiet && sudo docker compose up -d download-node-vpn-gateway download-node-qbittorrent'

echo "Cleaning up"
ssh -i "$SSH_KEY" "$SSH_DEST" 'cd ~/torrent && rm -f compose.yaml'

echo 'Deployment successful'
