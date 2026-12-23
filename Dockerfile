FROM mcr.microsoft.com/dotnet/sdk:10.0 AS depotdownloader

ARG DEPOT_DOWNLOADER_VERSION=3.4.0
RUN git clone --depth 1 --branch DepotDownloader_${DEPOT_DOWNLOADER_VERSION} \
      https://github.com/SteamRE/DepotDownloader.git /src

WORKDIR /src/DepotDownloader

RUN rm -f /src/global.json && \
    grep -rlE 'net9\.0' /src --include=*.csproj --include=*.props | xargs -r sed -i 's/net9\.0/net10.0/g' && \
    dotnet publish -c Release -r linux-x64 --self-contained true \
      -p:PublishSingleFile=true \
      -o /out

RUN chmod +x /out/DepotDownloader

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    gnupg \
    procps \
    libicu-dev \
    crudini \
    && curl -fsSL https://dl.winehq.org/wine-builds/winehq.key | \
        gpg --dearmor -o /usr/share/keyrings/winehq-archive.key \
    && echo "deb [arch=amd64,i386 signed-by=/usr/share/keyrings/winehq-archive.key] https://dl.winehq.org/wine-builds/debian/ trixie main" \
        > /etc/apt/sources.list.d/winehq.list \
    && apt-get update \
    && apt-get install -y --install-recommends winehq-stable \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV HOME=/home/steam \
    BASE_DIR=/home/steam/voyagers-of-nera

ENV SERVER_DIR=$BASE_DIR/server-files \
    BACKUP_DIR=$BASE_DIR/backups

ENV WINEPREFIX=/home/steam/.wine \
    WINEARCH=win64 \
    WINEDLLOVERRIDES="mscoree,mshtml=" \
    WINEDEBUG=-all \
    XDG_RUNTIME_DIR=/tmp/runtime-steam

COPY --from=depotdownloader /out/ /depotdownloader/

COPY branding /branding

RUN useradd -m -u 1000 -s /bin/bash steam \
    && mkdir -p $XDG_RUNTIME_DIR \
    && chown -R steam:steam $HOME $XDG_RUNTIME_DIR \
    && chmod -R 777 $HOME $XDG_RUNTIME_DIR

COPY --chown=steam:steam --chmod=755 ./scripts/*.sh /home/steam/server/

USER steam

WORKDIR /home/steam/server

HEALTHCHECK --start-period=5m \
            CMD pgrep "wine" > /dev/null || exit 1

ENTRYPOINT ["/home/steam/server/init.sh"]
