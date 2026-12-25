# DOWNLOAD NODE
A simpole secure download node - more description. Goal, simple easy configuration and set up. Automated vpn falilure, prevent leaks. Easy deployment. Use to seed open source and material you have permission to and to download, while protecting your own internet and network

*Disclaimer - do not use to download copyrighted content.

## HOW TO USE
Run `bash deploy.sh` in Git Bash from the repo root. Keep vpn.conf in root, fill in .env in root, based on .env.example.

Use SCP to transfer files, or manually load files onto usb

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

## COMMAND TO FORWARD IP
Access forward web - 
ssh -i "$SSH_KEY" -N -L 127.0.0.1:5095:127.0.0.1:5095 "$SSH_DEST"

Access on device at: 
http://127.0.0.1:5095

Web UI login is bypassed for all IPv4 clients.

## CONTAINER COMMANDS
Up
//TODO

Down
//TODO

Full delete
//TODO

## Architecture diagram
// TODO Mermaid diagram of containers

// TODO mermaid diagram of networks

## OTHER
Gluetun expects IP, not DNS. Find IP with:
```
nslookup dns_link
```

If using ssh key - (remembers in session for one hour)
```
eval "$(ssh-agent -s)"
ssh-add -t 1h ~/.ssh/uni_style_path
```

Each deployment stops and removes both service containers before uploading configuration, then recreates them in the background. Downloads and other bind-mounted data remain, `qBittorrent.conf` is replaced by the repo copy.

## LIMITATIONS
wipes container each deploy, simplify
web ui access unbound
expects wireguard configuration
lots of connections open for a single deploy

## LICENSE
MIT
