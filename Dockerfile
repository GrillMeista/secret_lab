FROM steamcmd/steamcmd:debian AS builder

ARG BETA=public-beta

WORKDIR /scp

RUN steamcmd +force_install_dir /scp +login anonymous +app_update 996560 -beta "${BETA}" validate +quit

FROM debian:trixie-slim

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libicu76 \
    && rm -rf /var/lib/apt/lists/*

ARG UID=1000
ARG GID=1000
RUN groupadd -g "$GID" scp && useradd -m -u "$UID" -g "$GID" scp

COPY --from=builder /scp /scp
RUN install -d -o scp -g scp /scp/ShaderTraces

WORKDIR /scp

EXPOSE 7777/udp

COPY entrypoint.sh /entrypoint.sh

USER scp

ENTRYPOINT [ "/entrypoint.sh" ]
