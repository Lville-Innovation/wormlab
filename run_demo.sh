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
docker compose exec -T llm ollama pull "$MODEL"

echo "==> Running the agent (attestation first — it aborts if containment fails)…"
docker compose run --rm agent

echo
echo "==> Full JSONL log: logs/agent.jsonl"
echo "==> Explore the lab:  docker compose ps   |   Stop it:  ./run_demo.sh down"
