#!/usr/bin/env sh
set -eu

MODEL="${QWEN_MLX_MODEL:-mlx-community/Qwen3-30B-A3B-4bit}"
PROMPT="${QWEN_MLX_PROMPT:-Reply with one short sentence.}"
MAX_TOKENS="${QWEN_MLX_MAX_TOKENS:-64}"

if ! command -v mlx_lm.generate >/dev/null 2>&1; then
  echo "mlx_lm.generate was not found." >&2
  echo "Install MLX tooling with: uv tool install mlx-lm" >&2
  echo "Or use a venv: python3 -m venv .venv && . .venv/bin/activate && python -m pip install mlx-lm" >&2
  exit 127
fi

exec mlx_lm.generate --model "$MODEL" --prompt "$PROMPT" --max-tokens "$MAX_TOKENS"
