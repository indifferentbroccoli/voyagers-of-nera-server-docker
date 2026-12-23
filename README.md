<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/voyagers-of-nera-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/voyagers-of-nera-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/voyagers-of-nera-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/voyagers-of-nera-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/voyagers-of-nera-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/voyagers-of-nera-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/voyagers-of-nera-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/voyagers-of-nera-server-docker)
Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Voyagers of Nera server hosting free for 2 days!](https://indifferentbroccoli.com/voyagers-of-nera-server-hosting)

## Voyagers of Nera Dedicated Server Docker

A Docker container for running a Voyagers of Nera dedicated server. Server files are downloaded with
[DepotDownloader](https://github.com/SteamRE/DepotDownloader). The server binary is
Windows-only and runs via Wine.

## Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU      | 4 cores | 6+ cores    |
| RAM      | 6GB     | 16GB        |
| Storage  | 15GB    | 40GB        |

## How to use

Copy the .env.example file to a new file called .env. Then use either `docker compose` or `docker run`

> [!IMPORTANT]
> The server runs as user and group 1000, not root. The folder you mount must be owned by that user, for example `sudo chown -R 1000:1000 ./voyagers-of-nera`.
> To use a different id, set `user: "1001:1001"` in docker compose or `--user 1001:1001` with docker run, and give your folder to that id instead.

### Docker compose

```yaml
services:
  voyagers-of-nera:
    platform: linux/amd64
    image: indifferentbroccoli/voyagers-of-nera-server-docker
    restart: unless-stopped
    container_name: voyagers-of-nera
    stop_grace_period: 30s
    ports:
      - 7777:7777/udp
      - 7778:7778/udp
    env_file:
      - .env
    volumes:
      - ./voyagers-of-nera:/home/steam/voyagers-of-nera
```

Then run:

```bash
docker compose up -d
```

### Docker Run

```bash
docker run -d \
    --restart unless-stopped \
    --platform linux/amd64 \
    --name voyagers-of-nera \
    --stop-timeout 30 \
    -p 7777:7777/udp \
    -p 7778:7778/udp \
    --env-file .env \
    -v ./voyagers-of-nera:/home/steam/voyagers-of-nera \
    indifferentbroccoli/voyagers-of-nera-server-docker
```

## Environment Variables

| Variable             | Default                     | Info                                                                                                     |
|----------------------|-----------------------------|----------------------------------------------------------------------------------------------------------|
| SERVER_NAME          | Indifferent Broccoli Server | Name shown in the server browser                                                                         |
| SERVER_PASSWORD      |                             | Password required to join. Leave empty for no password                                                   |
| MAX_PLAYERS          | 10                          | Maximum number of players (1-10)                                                                         |
| AUTOSAVE_TIMER       | 300                         | Seconds between autosaves (10-900)                                                                       |
| PORT                 | 7777                        | Game port (UDP). Must match the published host port                                                      |
| UPDATE_ON_START      | false                       | Download and validate server files on every startup. Set to `false` to skip                              |
| BACKUPS_TO_KEEP      | 5                           | Number of backups taken on startup to keep                                                               |
| NOSTEAM              | false                       | Set to `true` to start the server with `-NOSTEAM`                                                        |
| EOS_OVERRIDE_HOST_IP |                             | Optional: IP address advertised to players (no port). Leave unset to use the public IP automatically     |

## Server Settings

Settings can be edited in the config files located in `./voyagers-of-nera/server-files/BoatGame/Saved/PersistedData/CustomConfig`. If a setting has a variable in .env it will overwrite the config file.

> [!WARNING]
> The server _must_ be stopped to edit any config files as they'll be overwritten on server shutdown. 

## Join Code

Players can join with the invite code in `./voyagers-of-nera/server-files/BoatGame/Saved/DedicatedServerMagicJoinCode.txt`

## Backups

Automated backups are created on start using tar and saved to ./voyagers-of-nera/backups.

## Port Forwarding

Forward the following ports to your server:

* `7777/udp` - Game port
* `7778/udp` - Query port

> [!NOTE]
> The server advertises its own port to players, so to use a different port, change `PORT` and publish the
> same port on the host, along with the next port up. For example, with `PORT=7780`, publish `7780:7780/udp`
> and `7781:7781/udp`. Mapping `7780:7777/udp` will not work.

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/voyagers-of-nera-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
