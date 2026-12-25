# secure-download-node
A download server using qBittorrent behind a Gluetun WireGuard VPN. Deploy over SSH and access the Web UI through an SSH tunnel or Tailscale Serve.

Use only for content you have permission to download and redistribute, such as Linux images, open-source projects, and openly licensed datasets.

## Motivation

I wanted a dedicated, low power download server that operates independently of my personal computers and NAS. The goal was to isolate untrusted downloads, restrict network access, and support the distribution of open source software through BitTorrent.

This project also serves as a practical exercise in container networking, VPN routing, firewall configuration, and automated deployment on ARM hardware. I've enjoyed building and troubleshooting each part.

## How to use
The host needs Docker Engine with the Compose plugin and SSH access with sudo privileges. Use Bash on the deploying device. Tailscale is optional if the host is otherwise directly reachable.

1. Copy `.env.example` to `.env` and set the SSH destination and private key path.
2. Save a complete WireGuard configuration from your VPN provider as `vpn.conf`.
3. Adjust `qBittorrent.conf` as needed, then run `bash deploy.sh` from the repo root. Enter your SSH key passphrase and sudo password when prompted.

Deployment preserves existing settings by default and uploads `qBittorrent.conf` only when missing.

- `bash deploy.sh --overwrite-config` (`-oc`): replace the remote config with the repo copy.
- `bash deploy.sh --overwrite-data` (`-od`): delete qBittorrent settings/state and the finished/incomplete download folders, then initialize with the repo config. This permanently deletes those downloads.

Files deploy to `~/torrent` on the Pi. The local `.env` is not uploaded.

## Status
Not under active development. I add improvements as needed or when something interests me. There is no planned release schedule.

## Potential enhancements
- Test access from another device on the same network.
- Test isolation from inside the containers.
- Verify that traffic stops when the VPN fails and check for IP leaks.

## Tested on
- Raspberry Pi 5 with 8 GB RAM, Raspberry Pi OS Lite, Docker, and Tailscale.

## Docker container information
- `download-node-vpn-gateway`: Gluetun manages WireGuard, DNS, and firewall rules.
- `download-node-qbittorrent`: qBittorrent shares Gluetun's network and binds torrent traffic to `tun0`.

Images are pinned to stable releases. Update the tags in `compose.yaml` to upgrade.

| Component | Pinned version | Docker Hub | GitHub |
|---|---|---|---|
| Gluetun | `v3.41.3` | [qmcgaw/gluetun](https://hub.docker.com/r/qmcgaw/gluetun) | [Gluetun](https://github.com/qdm12/gluetun) |
| qBittorrent-nox (official image) | `5.3.1-1` | [qbittorrentofficial/qbittorrent-nox](https://hub.docker.com/r/qbittorrentofficial/qbittorrent-nox) | [Image packaging](https://github.com/qbittorrent/docker-qbittorrent-nox), [qBittorrent](https://github.com/qbittorrent/qBittorrent) |

## qBittorrent options
| Container path | Host path | Purpose |
|---|---|---|
| `/downloads/incomplete` | `~/torrent/downloads/incomplete` | Downloads in progress |
| `/downloads/finished` | `~/torrent/downloads/finished` | Completed files |
| `/config` | `~/torrent/config` | Settings and torrent state |

These folders survive container removal. Retrieve finished files with SCP or directly from the Pi's storage.

## Accessing qBittorrent-nox

### SSH tunnel
Run on your local device and leave the terminal open:
```bash
source .env
ssh -i "$SSH_KEY" -N -L 127.0.0.1:5095:127.0.0.1:5095 "$SSH_DEST"
```

Open `http://127.0.0.1:5095` on your local device.

### Tailscale Serve
Alternatively, run this on the host to access the Web UI through Tailscale without an SSH tunnel:
```bash
sudo tailscale serve --bg --tcp=5095 tcp://127.0.0.1:5095
```

Open `http://HOST_TAILSCALE_IP:5095` from a device with access through your tailnet. Replace `HOST_TAILSCALE_IP` with the host Tailscale IP.

To disable this Tailscale Serve endpoint, run on the host:
```bash
sudo tailscale serve --tcp=5095 off
```

### Access disclaimer

Web UI login is bypassed for all IPv4 clients. Docker publishes port 5095 only on the Pi's loopback address. Remote access relies on SSH authentication or your tailnet access rules when using Tailscale Serve. Local processes and containers that can reach the Web UI also get passwordless access.

## Container commands
Ensure the compose file is present, **on the Pi**:
```bash
cd ~/torrent
sudo docker compose up -d                  # Start
sudo docker compose down                   # Remove containers and network, keep data
sudo docker compose ps                     # Status
sudo docker compose logs --tail 100 download-node-vpn-gateway
sudo docker compose logs --tail 100 download-node-qbittorrent
```

For a full reset, run `sudo docker compose down`, back up anything needed, then delete `~/torrent`. Deleting that folder deletes downloads, configuration, and VPN credentials.

## Architecture diagram

### Containers and persistent files on the Pi

```mermaid
flowchart LR
    subgraph Files["Files on the Pi: ~/torrent"]
        W["wg0.conf"]
        C["config/"]
        D["downloads/"]
    end
    subgraph Containers["Docker containers sharing Gluetun's network namespace"]
        G["Gluetun container: VPN and firewall"]
        Q["qBittorrent container: download client"]
    end
    W -->|"Read-only mount: /gluetun/wireguard/wg0.conf"| G
    C -->|"Read/write mount: /config"| Q
    D -->|"Read/write mount: /downloads"| Q
```

### Web UI access and VPN traffic

```mermaid
flowchart LR
    B[Local browser :5095] -->|SSH tunnel| P[Host loopback :5095]
    P --> N[Shared Gluetun / qBittorrent network namespace]
    N -->|tun0 / WireGuard| V[VPN provider]
    V --> I[Torrent peers]
```

## Other
- For a custom VPN endpoint, use the server IP and port supplied by your provider. If given a hostname, `nslookup HOSTNAME` can resolve it, Gluetun requires an IP address.
- Cache your SSH key in an agent for one hour to avoid repeated passphrase prompts:
```bash
eval "$(ssh-agent -s)"
ssh-add -t 1h /path/to/your/private_key
```

## Limitations
- Requires a working provider WireGuard configuration and a healthy VPN before qBittorrent starts. Check Gluetun logs if startup fails.
- Uses multiple SSH/SCP connections per deployment. The `ssh-agent` commands in [Other](#other) avoid repeated key passphrase prompts. Sudo authentication is separate.
- Pinned images require manual version updates.

## Maintainer
[Charles Munich](https://github.com/charlesmunich)

## License
[MIT](LICENSE)
