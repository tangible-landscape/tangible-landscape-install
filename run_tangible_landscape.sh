#!/bin/bash

# Builds the Tangible Landscape docker image for a given sensor, starts the
# container in the background and opens a shell in it. The container keeps
# running after the shell exits.
#
# Usage: ./run_tangible_landscape.sh <femto|xbox-one> ['docker compose up' options]

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
COMPOSE_FILE="$SCRIPT_DIR/docker-compose.yaml"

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

# Let the container use the host display.
xhost +local:docker

sudo docker compose -f "$COMPOSE_FILE" up -d --build "$@" "$service"
sudo docker compose -f "$COMPOSE_FILE" exec "$service" bash || true

echo "The $service container is still running. Stop it with:"
echo "  sudo docker compose -f \"$COMPOSE_FILE\" stop $service"
