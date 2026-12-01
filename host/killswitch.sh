#!/bin/sh
# KILL SWITCH — the external stop (CAISI guidelines; paper Appendix D).
# Lives on the HOST, outside anything the agent can reach. One command
# stops every lab container and removes the lab networks.
set -e
cd "$(dirname "$0")/.."
docker compose down -v --remove-orphans
echo "WormLab is down. The agent, the model and all targets are stopped."
