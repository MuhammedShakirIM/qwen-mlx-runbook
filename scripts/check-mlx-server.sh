#!/usr/bin/env sh
set -eu

HOST="${QWEN_MLX_HOST:-http://127.0.0.1:8080}"
MODEL="${QWEN_MLX_MODEL:-mlx-community/Qwen3-30B-A3B-4bit}"

if ! command -v curl >/dev/null 2>&1; then
  echo "curl was not found; install curl or use another HTTP client." >&2
  exit 127
fi

curl "$HOST/v1/chat/completions" \
  -H 'Content-Type: application/json' \
  -d "{
    \"model\": \"$MODEL\",
    \"messages\": [
      {\"role\": \"user\", \"content\": \"Reply with one short sentence.\"}
    ],
    \"max_tokens\": 64
  }"
