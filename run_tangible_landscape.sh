#!/bin/bash

# Builds and runs the Tangible Landscape docker container for a given sensor.
#
# Usage: ./run_tangible_landscape.sh <femto|k4a|xbox-one> ['docker compose up' options]

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
COMPOSE_FILE="$SCRIPT_DIR/docker-compose.yaml"

usage() {
    echo "Usage: $(basename "$0") <femto|k4a|xbox-one> [extra 'docker compose up' options]" >&2
    exit 1
}

[ $# -ge 1 ] || usage
service="$1"
shift

case "$service" in
    femto|k4a) up_flags=(--build) ;;
    xbox-one)  up_flags=(-d --build --force-recreate) ;;
    *)         echo "Unknown sensor: $service" >&2; usage ;;
esac

sudo xhost +local:docker
sudo docker compose -f "$COMPOSE_FILE" up "${up_flags[@]}" "$@" "$service"
