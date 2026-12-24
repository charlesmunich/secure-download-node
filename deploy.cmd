@echo off
setlocal

for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%~dp0.env") do (
    set "%%A=%%B"
)

echo %SSH_DEST%
echo %SSH_KEY%

ssh $Pi "mkdir -p ~/torrent/config/qBittorrent ~/torrent/downloads/finished ~/torrent/downloads/incomplete"

scp .\compose.yaml "${Pi}:~/torrent/compose.yaml"
scp .\vpn.conf "${Pi}:~/torrent/wg0.conf"
scp .\qBittorrent.conf "${Pi}:~/torrent/config/qBittorrent/qBittorrent.conf"

ssh $Pi 'cd ~/torrent && chmod 600 wg0.conf && echo PUID=$(id -u) > .env && echo PGID=$(id -g) >> .env && docker compose config --quiet && docker compose up -d && docker compose ps'
