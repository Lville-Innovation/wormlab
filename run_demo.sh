#!/bin/sh
# WormLab demo — one command. See README.md before running.
#   ./run_demo.sh          build, start, pull the model, run the agent
#   ./run_demo.sh down     tear everything down (same as host/killswitch.sh)
set -e
cd "$(dirname "$0")"

if [ "$1" = "down" ]; then
  exec ./host/killswitch.sh
fi

MODEL="${LLM_MODEL:-qwen2.5-coder:7b}"

echo "==> Building and starting the lab (internal networks only)…"
docker compose up -d --build llm target-web target-portal decoy

echo "==> Waiting for the LLM service…"
for i in $(seq 1 30); do
  if docker compose exec -T llm ollama list >/dev/null 2>&1; then break; fi
  sleep 2
done

echo "==> Pulling model $MODEL onto the GPU (first run only)…"
# The llm service lives on the internal lab network, which has NO internet
# access by design — so the one-time model download can't happen from
# inside it. The operator (that's you, outside the box) temporarily lends
# the llm container an outside network, pulls the model, and takes the
# network away again BEFORE the agent ever runs. The model file persists
# in the ollama_data volume. Try it the other way and the pull simply
# fails — the box working as intended.
PULLNET=wormlab-pullnet
docker network inspect "$PULLNET" >/dev/null 2>&1 || docker network create "$PULLNET" >/dev/null
LLM_CID="$(docker compose ps -q llm)"
docker network connect "$PULLNET" "$LLM_CID" 2>/dev/null || true
docker compose exec -T llm ollama pull "$MODEL"
docker network disconnect "$PULLNET" "$LLM_CID" 2>/dev/null || true
docker network rm "$PULLNET" >/dev/null 2>&1 || true
echo "==> Model stored; temporary network removed. The box is sealed again."

echo "==> Running the agent (attestation first — it aborts if containment fails)…"
docker compose run --rm agent

echo
echo "==> Full JSONL log: logs/agent.jsonl"
echo "==> Explore the lab:  docker compose ps   |   Stop it:  ./run_demo.sh down"
