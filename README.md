# CloudDesk

A lightweight browser gateway to this computer's desktop: an HTML5 client, encrypted session
tokens, and `guacd` talking RDP to the local `xrdp`.

```
Browser --WebSocket--> web (guacamole-lite) --TCP--> guacd --RDP--> xrdp :3389 on the host
```

This branch (`main`) is the **release**: only what is needed to run the published images,
written by CI from the `Development` branch. The source code, Dockerfile and development notes
are on [`Development`](https://github.com/thrinadsanjay/CloudDesk/tree/Development).

## Requirements

* Docker Engine with the Compose plugin (rootful or rootless)
* `xrdp` on the host, listening on port 3389, with an X11 desktop session
* Linux accounts that can sign in through xrdp

## Install

```bash
git clone --depth 1 --branch main https://github.com/thrinadsanjay/CloudDesk.git clouddesk
cd clouddesk
cp .env.example .env
sed -i "s/^TOKEN_KEY=.*/TOKEN_KEY=$(openssl rand -hex 16)/" .env
sed -i "s/^ADMIN_PASSWORD=.*/ADMIN_PASSWORD=$(openssl rand -hex 12)/" .env
chmod 600 .env
docker compose up -d
```

Open `http://127.0.0.1:9080`, sign in to the admin console as `admin` with the
`ADMIN_PASSWORD` from `.env`, and connect to the desktop with a Linux username and password
that xrdp accepts.

With rootless Docker, set `RDP_HOST=10.0.2.2` in `.env`.

## Settings (`.env`)

| Variable | Default | Meaning |
| --- | --- | --- |
| `TOKEN_KEY` | (required) | Session token encryption key, exactly 32 characters (`openssl rand -hex 16`) |
| `ADMIN_PASSWORD` | (required) | Password of the first administrator, created on the first start |
| `ADMIN_USER` | `admin` | Name of the first administrator |
| `GATE_PASSWORD` | empty | Extra password asked before an RDP session (empty: off) |
| `RDP_USERNAME` | empty | Username filled in on the login form |
| `WEB_BIND`, `WEB_PORT` | `127.0.0.1`, `9080` | HTTP address and port |
| `TLS_BIND`, `TLS_PORT` | `127.0.0.1`, `9443` | HTTPS address and port |
| `TLS_AUTOGEN` | `true` | Create a self-signed certificate on the first start |
| `RDP_HOST`, `RDP_PORT` | `host.docker.internal`, `3389` | xrdp as seen from the containers |
| `DESKTOP_NAME`, `DISPLAY_HOSTNAME` | `Linux Desktop`, `localhost` | Names shown in the UI |
| `LOG_LEVEL` | `NORMAL` | guacamole-lite logging: `ERRORS`, `NORMAL`, `VERBOSE` |

The gateway listens on `127.0.0.1` by default. To reach it from other computers, put a reverse
proxy with TLS in front of it, or set `WEB_BIND=0.0.0.0` on a trusted network.

## Data and backups

| Volume | Contents |
| --- | --- |
| `clouddesk-data` | users, desktops, session history |
| `clouddesk-logos` | built-in and uploaded logos |
| `clouddesk-certs` | the TLS certificate (replace `cert.pem` and `key.pem` to use your own) |

Back up a volume with
`docker run --rm -v <project>_clouddesk-data:/data -v "$PWD":/backup busybox tar czf /backup/clouddesk-data.tgz -C /data .`

## Upgrade

```bash
git pull
docker compose pull
docker compose up -d
```

Each commit on `main` pins the images by digest, so `git pull` decides exactly what runs.
