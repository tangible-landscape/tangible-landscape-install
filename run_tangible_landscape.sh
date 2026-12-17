#!/bin/bash

# Builds the Tangible Landscape docker image for a given sensor, starts the
# container in the background and opens a shell in it. The container keeps
# running after the shell exits.
#
# The container runs as the user who runs this script and uses that user's
# GRASS projects. The user and the GRASS database directory are written to
# the .env file next to docker-compose.yaml on the first run.
#
# Usage: ./run_tangible_landscape.sh <femto|xbox-one> ['docker compose up' options]

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
COMPOSE_FILE="$SCRIPT_DIR/docker-compose.yaml"
ENV_FILE="$SCRIPT_DIR/.env"

usage() {
    echo "Usage: $(basename "$0") <femto|xbox-one> [extra 'docker compose up' options]" >&2
    exit 1
}

[ $# -ge 1 ] || usage
service="$1"
shift

case "$service" in
    femto|xbox-one) ;;
    *) echo "Unknown sensor: $service" >&2; usage ;;
esac

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this script as your regular user, not as root or with sudo." >&2
    exit 1
fi

# Docker Compose reads its variables from .env. Add the ones describing the
# current user unless they are already set there.
env_has() {
    grep -q "^$1=" "$ENV_FILE" 2> /dev/null
}
if [ -s "$ENV_FILE" ] && [ -n "$(tail -c 1 "$ENV_FILE")" ]; then
    echo >> "$ENV_FILE"
fi
env_has TL_UID || echo "TL_UID=$(id -u)" >> "$ENV_FILE"
env_has TL_GID || echo "TL_GID=$(id -g)" >> "$ENV_FILE"
if ! env_has TL_GRASSDATA_DIR; then
    mkdir -p "$HOME/grassdata"
    echo "TL_GRASSDATA_DIR=$HOME/grassdata" >> "$ENV_FILE"
fi

# Let the container use the host display.
xhost +local:docker

sudo docker compose -f "$COMPOSE_FILE" up -d --build "$@" "$service"
sudo docker compose -f "$COMPOSE_FILE" exec "$service" bash || true

echo "The $service container is still running. Stop it with:"
echo "  sudo docker compose -f \"$COMPOSE_FILE\" stop $service"
