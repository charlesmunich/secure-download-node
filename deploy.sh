#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

echo 'Beginning deployment'

source .env
: "${SSH_DEST:?Set SSH_DEST in .env}"
: "${SSH_KEY:?Set SSH_KEY in .env}"

validation_errors=0

if [[ ! -f "$SSH_KEY" ]]; then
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
    exit 1
fi

o_config=false
o_data=false

for arg in "$@"; do
    case "$arg" in
        -oc|--overwrite-config)
            o_config=true
            ;;
        -od|--overwrite-data)
            o_data=true
            ;;
        *)
            echo "Unknown argument: $arg" >&2
            exit 1
            ;;
    esac
done

ssh -t -i "$SSH_KEY" "$SSH_DEST" 'if [ -f ~/torrent/compose.yaml ]; then cd ~/torrent && sudo docker compose down; fi'
echo 'Containers stopped'

if [[ "$o_data" == true ]]; then
    ssh -t -i "$SSH_KEY" "$SSH_DEST" 'sudo rm -rf -- ~/torrent/config/qBittorrent ~/torrent/downloads/finished ~/torrent/downloads/incomplete'
fi

ssh -i "$SSH_KEY" "$SSH_DEST" 'mkdir -p ~/torrent/config/qBittorrent/config ~/torrent/downloads/finished ~/torrent/downloads/incomplete'
echo 'Directories present'

remote_config=$(ssh -i "$SSH_KEY" "$SSH_DEST" 'if [ -f ~/torrent/config/qBittorrent/config/qBittorrent.conf ]; then printf present; else printf missing; fi')
if [[ "$o_config" == true || "$remote_config" == missing ]]; then
    scp -i "$SSH_KEY" ./qBittorrent.conf "${SSH_DEST}:~/torrent/config/qBittorrent/config/qBittorrent.conf"
fi

scp -i "$SSH_KEY" ./compose.yaml "${SSH_DEST}:~/torrent/compose.yaml"
scp -i "$SSH_KEY" ./vpn.conf "${SSH_DEST}:~/torrent/wg0.conf"
echo 'Files transferred'

echo 'Containers starting'
ssh -t -i "$SSH_KEY" "$SSH_DEST" 'cd ~/torrent && chmod 600 wg0.conf && sudo docker compose config --quiet && sudo docker compose up -d download-node-vpn-gateway download-node-qbittorrent'

echo 'Deployment successful'
