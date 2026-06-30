# Local MLX Qwen Setup

## Overview

This guide bootstraps a local Qwen model runtime with Apple MLX through
`mlx-lm`. It is intended for Apple Silicon, specifically an M1 Max with
64 GB unified memory.

The selected default model is:

```text
mlx-community/Qwen3-30B-A3B-4bit
```

The coding-specialized alternative is:

```text
mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit
```

Model artifacts come from Hugging Face model repositories. They are
downloaded on demand by `mlx-lm` or Hugging Face tooling when you run the
chat or server commands. This repository does not contain model weights,
tokenizer downloads, cache files, or generated runtime artifacts.

The default 4-bit model repository is approximately 17.2 GB. Expect
roughly 17-20 GB of local disk use before cache overhead.

## Install MLX Tooling

Preferred install when `uv` is available:

```sh
uv tool install mlx-lm
```

Fallback Python virtual environment flow:

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install mlx-lm
```

Confirm the command is visible:

```sh
mlx_lm --help
```

If you installed inside `.venv`, activate the virtual environment before
running the remaining commands.

## Primary Autonomous Bring-up

Run the bring-up helper to trigger the first model download, verify a
short prompt, start server mode, and confirm the OpenAI-compatible local
endpoint:

```sh
scripts/bring-up-qwen-mlx.sh
```

On first use, this downloads model artifacts from the Hugging Face model
repository for `mlx-community/Qwen3-30B-A3B-4bit`. The helper writes
runtime files under `artifacts/runtime/`, which is ignored by git:

```text
artifacts/runtime/qwen-mlx-server.log
artifacts/runtime/qwen-mlx-server.pid
```

After successful verification, the local server is available at:

```text
http://127.0.0.1:8080
```

The helper keeps the underlying commands simple and visible:

```sh
mlx_lm.generate --model mlx-community/Qwen3-30B-A3B-4bit --prompt "Reply with one short sentence." --max-tokens 64
mlx_lm.server --model mlx-community/Qwen3-30B-A3B-4bit --host 127.0.0.1 --port 8080
```

If port `8080` is already occupied, choose another local port:

```sh
QWEN_MLX_PORT=8081 scripts/bring-up-qwen-mlx.sh
```

## Run Interactive Chat

Start chat mode with the default general assistant model:

```sh
mlx_lm.chat --model mlx-community/Qwen3-30B-A3B-4bit
```

To use the code-focused alternative:

```sh
mlx_lm.chat --model mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit
```

The first run downloads the model files from Hugging Face into the local
Hugging Face cache, unless cache-related environment variables change that
location.

## Run Local Server

Start the default model server:

```sh
mlx_lm.server --model mlx-community/Qwen3-30B-A3B-4bit
```

Current `mlx-lm` server builds expose an OpenAI-compatible API on
`http://127.0.0.1:8080` by default, including `/v1/chat/completions`.
In another terminal, verify the server with:

```sh
curl http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "mlx-community/Qwen3-30B-A3B-4bit",
    "messages": [
      {"role": "user", "content": "Reply with one short sentence."}
    ],
    "max_tokens": 64
  }'
```

If your installed `mlx-lm` version prints a different host or port at
startup, use that address in the curl command.

## Helper Scripts

The scripts in `scripts/` reduce repeated typing while keeping the direct
commands above as the source of truth.

Interactive chat:

```sh
scripts/chat-qwen-mlx.sh
```

One-shot prompt:

```sh
scripts/prompt-qwen-mlx.sh
```

Autonomous prompt, server start, and server verification:

```sh
scripts/bring-up-qwen-mlx.sh
```

Local server:

```sh
scripts/serve-qwen-mlx.sh
```

Server verification:

```sh
scripts/check-mlx-server.sh
```

Each script accepts environment variable overrides:

```sh
QWEN_MLX_MODEL=mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit scripts/chat-qwen-mlx.sh
QWEN_MLX_HOST=http://127.0.0.1:8080 scripts/check-mlx-server.sh
QWEN_MLX_PORT=8081 scripts/bring-up-qwen-mlx.sh
```

## Git and Artifact Policy

Commit only documentation, scripts, examples, and lightweight
configuration required to reproduce this setup.

Never commit Hugging Face cache directories, MLX cache directories, model
weights, tokenizer downloads copied from cache, generated runtime files,
or machine-local environment files.

A future machine must obtain model artifacts by running the documented
commands, not by pulling artifacts from git. Do not use Git LFS for model
weights in this repository.

By default, Hugging Face tooling commonly caches under a user cache path
such as `~/.cache/huggingface/hub/`. Environment variables such as
`HF_HOME` or `HF_HUB_CACHE` can change that location. If you choose an
in-repo cache location, `.gitignore` is configured to keep common cache
folders and model artifacts out of git.

## Troubleshooting

If `mlx_lm` is missing, install it with:

```sh
uv tool install mlx-lm
```

or activate the local virtual environment and install:

```sh
python -m pip install mlx-lm
```

If the first run is slow, check whether the model is still downloading.
The default model is large enough that the initial download can take a
while on slower networks.

If the server verification fails, confirm that `mlx_lm.server` is still
running and that the host and port in the curl command match the address
printed by the server.
