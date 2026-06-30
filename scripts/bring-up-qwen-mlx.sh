#!/usr/bin/env sh
set -eu

MODEL="${QWEN_MLX_MODEL:-mlx-community/Qwen3-30B-A3B-4bit}"
HOST="${QWEN_MLX_HOST:-127.0.0.1}"
PORT="${QWEN_MLX_PORT:-8080}"
PROMPT="${QWEN_MLX_PROMPT:-Reply with one short sentence.}"
MAX_TOKENS="${QWEN_MLX_MAX_TOKENS:-64}"
RUNTIME_DIR="${QWEN_MLX_RUNTIME_DIR:-artifacts/runtime}"
LOG_FILE="$RUNTIME_DIR/qwen-mlx-server.log"
PID_FILE="$RUNTIME_DIR/qwen-mlx-server.pid"
SERVER_URL="http://$HOST:$PORT"

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "$1 was not found." >&2
    echo "Install MLX tooling with: uv tool install mlx-lm" >&2
    echo "Or use a venv: python3 -m venv .venv && . .venv/bin/activate && python -m pip install mlx-lm" >&2
    exit 127
  fi
}

require_command mlx_lm.generate
require_command mlx_lm.server
require_command curl

mkdir -p "$RUNTIME_DIR"

echo "Running prompt smoke test with model: $MODEL"
mlx_lm.generate --model "$MODEL" --prompt "$PROMPT" --max-tokens "$MAX_TOKENS"

if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" >/dev/null 2>&1; then
  echo "Server already appears to be running with pid $(cat "$PID_FILE")."
else
  echo "Starting mlx_lm.server at $SERVER_URL"
  nohup mlx_lm.server --model "$MODEL" --host "$HOST" --port "$PORT" >"$LOG_FILE" 2>&1 &
  echo "$!" >"$PID_FILE"
fi

echo "Waiting for server to accept requests..."
attempt=1
while [ "$attempt" -le 60 ]; do
  if curl -fsS "$SERVER_URL/v1/chat/completions" \
    -H 'Content-Type: application/json' \
    -d "{
      \"model\": \"$MODEL\",
      \"messages\": [
        {\"role\": \"user\", \"content\": \"Reply with one short sentence.\"}
      ],
      \"max_tokens\": $MAX_TOKENS
    }" >/dev/null 2>&1; then
    echo "Server verified: $SERVER_URL"
    echo "PID file: $PID_FILE"
    echo "Log file: $LOG_FILE"
    exit 0
  fi

  if [ -f "$PID_FILE" ] && ! kill -0 "$(cat "$PID_FILE")" >/dev/null 2>&1; then
    echo "mlx_lm.server exited before verification. Log follows:" >&2
    cat "$LOG_FILE" >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  sleep 2
done

echo "Server did not respond at $SERVER_URL within the timeout. Log follows:" >&2
cat "$LOG_FILE" >&2
exit 1
