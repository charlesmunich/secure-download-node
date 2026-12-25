: Setup

@echo off
setlocal
cd /d "%~dp0" || exit /b 1

: Begin 
echo Beginning deployment

: Set env
for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%~dp0.env") do (
    set "%%A=%%B"
)
echo Enviromental variables set:
echo %SSH_DEST%
echo %SSH_KEY%

: Clean existing
ssh -i "%SSH_KEY%" "%SSH_DEST%" "cd ~/torrent && docker rm ownload-node-vpn-gateway download-node-qbitorrent"

: Set up dir
ssh -i "%SSH_KEY%" "%SSH_DEST%" "mkdir -p ~/torrent/config/qBittorrent ~/torrent/downloads/finished ~/torrent/downloads/incomplete"
if errorlevel 1 exit /b 1
echo 'Directories created'

: Transfer files
scp -i "%SSH_KEY%" .\compose.yaml "%SSH_DEST%:~/torrent/compose.yaml"
if errorlevel 1 exit /b 1
scp -i "%SSH_KEY%" .\vpn.conf "%SSH_DEST%:~/torrent/wg0.conf"
if errorlevel 1 exit /b 1
scp -i "%SSH_KEY%" .\qBittorrent.conf "%SSH_DEST%:~/torrent/config/qBittorrent/qBittorrent.conf"
if errorlevel 1 exit /b 1
echo Files transferred

: Begin container
ssh -i "%SSH_KEY%" "%SSH_DEST%" "cd ~/torrent && sudo docker compose up -d download-node-vpn-gateway download-node-qbitorrent && docker compose ps"
if errorlevel 1 exit /b 1

echo Node started   

: Done
echo Success