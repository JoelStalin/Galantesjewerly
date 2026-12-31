#!/usr/bin/env bash
# Removes galantes_* containers that do not belong to the "galantesjewelry" compose project.
# Volumes and images are kept; compose recreates the container with the repo's config.
set -euo pipefail
PROJECT="${COMPOSE_PROJECT:-galantesjewelry}"
for id in $(docker ps -aq --filter "name=^galantes_"); do
  name=$(docker inspect -f '{{.Name}}' "$id")
  project=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.project"}}' "$id")
  if [ "$project" != "$PROJECT" ]; then
    echo "removing orphan container ${name#/} (project='${project}')"
    docker rm -f "$id" >/dev/null
  fi
done
