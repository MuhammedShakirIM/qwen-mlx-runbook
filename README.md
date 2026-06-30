# Local MLX Qwen Bootstrap

This repo documents a reproducible local setup for running Qwen with
`mlx-lm` on Apple Silicon. The target machine for this bootstrap is an
M1 Max with 64 GB unified memory.

Default model:

```text
mlx-community/Qwen3-30B-A3B-4bit
```

Code-focused alternative:

```text
mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit
```

The default 4-bit model repository is about 17.2 GB, so plan for roughly
17-20 GB of disk use before normal Hugging Face cache overhead.

Follow the full guide in [docs/local-mlx-qwen.md](docs/local-mlx-qwen.md).

Quick commands:

```sh
uv tool install mlx-lm
mlx_lm.chat --model mlx-community/Qwen3-30B-A3B-4bit
mlx_lm.server --model mlx-community/Qwen3-30B-A3B-4bit
```

Helper scripts are available under `scripts/`, but the guide keeps the
underlying `mlx_lm` commands visible so the setup is easy to reproduce.
