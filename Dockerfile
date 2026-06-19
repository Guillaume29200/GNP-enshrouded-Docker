FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        wget \
        tar \
        unzip \
        jq \
        xvfb \
        xauth \
        x11-utils \
        procps \
        gosu \
        wine \
        wine32 \
        wine64 \
        winbind \
        cabextract \
        lib32gcc-s1 \
        lib32stdc++6 \
        libcurl4-gnutls-dev:i386 \
        libsdl2-2.0-0:i386 \
        libtinfo6:i386 \
        libncurses6:i386 \
        libstdc++6:i386 \
        zlib1g:i386 && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 -s /bin/bash gnp && \
    mkdir -p \
        /opt/steamcmd \
        /opt/games/server \
        /opt/games/config \
        /opt/wine \
        /home/gnp/.steam \
        /tmp/dumps && \
    chown -R gnp:gnp \
        /opt/steamcmd \
        /opt/games \
        /opt/wine \
        /home/gnp/.steam \
        /tmp/dumps

USER gnp
WORKDIR /opt/steamcmd

RUN wget -qO steamcmd_linux.tar.gz https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz && \
    tar -xzf steamcmd_linux.tar.gz && \
    rm steamcmd_linux.tar.gz && \
    HOME=/home/gnp ./steamcmd.sh +quit

USER root

COPY scripts/ /scripts/
RUN chmod +x /scripts/*.sh

# ----------------------------
# GNP Standard Variables
# ----------------------------
ENV GNP_TZ="Europe/Paris"
ENV GNP_PUID="1000"
ENV GNP_PGID="1000"

ENV GNP_INSTALL_DIR="/opt/games/server"
ENV GNP_STEAM_APP_ID="2278520"
ENV GNP_STEAM_USER="anonymous"
ENV GNP_STEAM_PASSWORD=""
ENV GNP_GAME_UPDATE="true"
ENV GNP_VALIDATE_FILES="false"

ENV GNP_SERVER_NAME="GNP Enshrouded Server"
ENV GNP_SERVER_PASSWORD=""
ENV GNP_MAX_PLAYERS="16"

ENV GNP_GAME_PORT="15636"
ENV GNP_QUERY_PORT="15637"

ENV GNP_USE_WINE="true"
ENV GNP_WINEPREFIX="/opt/wine/enshrouded"
ENV GNP_WINEARCH="win64"
ENV GNP_DISPLAY=":99"
ENV GNP_XVFB_RESOLUTION="1024x768x16"
ENV GNP_WINEDEBUG="-all"

ENV GNP_START_ARGS=""

WORKDIR /opt/games/server

EXPOSE 15636/udp
EXPOSE 15637/udp

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=3 CMD /scripts/healthcheck.sh

ENTRYPOINT ["/scripts/entrypoint.sh"]
