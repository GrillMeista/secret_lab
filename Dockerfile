FROM steamcmd/steamcmd:debian AS builder

ARG BETA=public-beta
ARG BETA_PASSWORD=""

WORKDIR /scp

RUN steamcmd +force_install_dir /scp +login anonymous \
    +app_update 996560 -beta "${BETA}" ${BETA_PASSWORD:+-betapassword "$BETA_PASSWORD"} validate +quit

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libicu72 \
    && rm -rf /var/lib/apt/lists/*

ARG UID=1000
ARG GID=1000
RUN groupadd -g "$GID" scp && useradd -m -u "$UID" -g "$GID" scp

COPY --from=builder --chown=scp:scp /scp /scp

WORKDIR /scp

EXPOSE 7777/udp

COPY entrypoint.sh /entrypoint.sh

USER scp

ENTRYPOINT [ "/entrypoint.sh" ]
