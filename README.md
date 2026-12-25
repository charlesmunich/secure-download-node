# DOWNLOAD NODE
A simpole secure download node - more description. Goal, simple easy configuration and set up. Automated vpn falilure, prevent leaks. Easy deployment.

## HOW TO USE
Run deploy.ps1 from repo root. Keep vpn.conf in root, fill in .env in root, based on .env.example

## TESTED ON:
PI 5 8GB
PI OS Lite
Tailscale
Docker

## DOCKER CONTAINER INFORMATION
Wireguard (provide conf)
Glueten (manage wg within container)
QbittorrentNOX (torrenting)
SSH into web ui (manage torrents)

## QBITTORRENT OPTIONS
Downloads/Incomplete in progress
Dwonloads/Finished complete torrents
no seeding (if preffered)


## COMMAND TO FORWARD IP
Access forward web - 
ssh -N -L 5095:$TAILSCALE_IP:8080 $SSH_DEST

Access on device at: 
https://127.0.0.1:5095

## CONTAINER COMMANDS
Up
//TODO

Down
//TODO

Full delete
//TODO

## LICENSE
MIT