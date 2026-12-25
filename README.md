# DOWNLOAD NODE
A simpole secure download node - more description. Goal, simple easy configuration and set up. Automated vpn falilure, prevent leaks. Easy deployment.

## HOW TO USE
Run `bash deploy.sh` in Git Bash from the repo root. Keep vpn.conf in root, fill in .env in root, based on .env.example.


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

currently wipes conf, make sure to edit the conf you upload if you make changes

## LIMITATIONS
web ui access unbound

## LICENSE
MIT
