---
baseline_commit: 74ffb0c1610c60bacb0c8f563916646d26ff0fea
---

# Story 1.1: Local MLX Qwen Model Bootstrap

Status: review

## Story

As a local AI developer,
I want the dev-story workflow to install MLX tooling, intentionally download the selected Qwen open-weight model, start it locally, and verify that I can prompt it on this M1 Max 64 GB machine,
so that the story finishes with a working local model prompt surface without committing any model weights or cache artifacts to git.

## Acceptance Criteria

1. The repository contains committed instruction files and helper scripts that explain how to install MLX tooling, download the selected model, run chat mode, run one-shot prompt mode, run server mode, and verify the model is responding.
2. The selected default model is `mlx-community/Qwen3-30B-A3B-4bit`; the coding-specialized alternative is documented as `mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit`.
3. The story implementation documents that model artifacts come from Hugging Face model repositories and are downloaded on demand by `mlx-lm` or Hugging Face tooling.
4. All local model artifacts, Hugging Face caches, MLX caches, downloaded weights, generated runtime logs, and local environment files are excluded by `.gitignore`.
5. The committed repo contains only lightweight docs/scripts/configuration needed to reproduce the setup on another compatible machine; downloaded model/cache/runtime artifacts remain untracked and ignored.
6. The dev-story run installs `mlx-lm` if missing, preferring `uv tool install mlx-lm` and falling back to a local ignored Python virtual environment only if needed.
7. The dev-story run intentionally downloads the default model artifacts by running a real local prompt command against `mlx-community/Qwen3-30B-A3B-4bit`.
8. The dev-story run verifies the model responds to a non-interactive local prompt and records the exact command/result summary in the Dev Agent Record.
9. The dev-story run starts local server mode, verifies it with a minimal `/v1/chat/completions` curl request, and leaves the user with either a running local server URL or clear instructions for starting it.
10. Verification includes `git status --short` and `git check-ignore` checks proving downloaded model artifacts, logs, pid files, caches, and env files are not being committed.
11. If installation or model download fails because of network, disk, Hugging Face access, or toolchain errors, the dev agent must halt with the exact failure, not mark the story complete.

## Tasks / Subtasks

- [x] Create repo documentation for the local MLX model setup. (AC: 1, 2, 3, 6, 7)
  - [x] Add a top-level `README.md` or `docs/local-mlx-qwen.md` with the recommended model, hardware target, expected disk footprint, install steps, run steps, and troubleshooting.
  - [x] State that `mlx-community/Qwen3-30B-A3B-4bit` is the default general assistant model.
  - [x] State that `mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit` is the code-focused alternative.
  - [x] Document that the default 4-bit model is approximately 17.2 GB, so users should expect roughly 17-20 GB of disk use before cache overhead.

- [x] Add reproducible commands for installing and running MLX. (AC: 1, 6, 7)
  - [x] Include `uv tool install mlx-lm` as the preferred installation command if `uv` is available.
  - [x] Include a fallback Python virtual environment flow using `python3 -m venv .venv`, `. .venv/bin/activate`, and `python -m pip install mlx-lm`.
  - [x] Include chat startup: `mlx_lm.chat --model mlx-community/Qwen3-30B-A3B-4bit`.
  - [x] Include server startup: `mlx_lm.server --model mlx-community/Qwen3-30B-A3B-4bit`.
  - [x] Include a server verification request against the local server. Use the endpoint/shape supported by the installed `mlx-lm` version and document any version-specific difference clearly.

- [x] Add optional helper scripts without hiding the underlying commands. (AC: 1, 6, 7)
  - [x] Create scripts only if they reduce repeated typing; keep them small and readable.
  - [x] Suggested scripts: `scripts/chat-qwen-mlx.sh`, `scripts/serve-qwen-mlx.sh`, and optionally `scripts/check-mlx-server.sh`.
  - [x] Scripts must fail clearly when `mlx_lm` is missing and tell the user which install command to run.
  - [x] Scripts must not commit downloaded model artifacts, copy cache files into the repo, or hardcode machine-specific absolute cache paths.

- [x] Add `.gitignore` rules for model and runtime artifacts. (AC: 4, 5, 8)
  - [x] Ignore local virtual environments: `.venv/`, `venv/`.
  - [x] Ignore local cache folders if users choose to put caches inside the repo: `.cache/`, `.hf-cache/`, `.huggingface/`, `.mlx-cache/`, `models/`, `model-cache/`, `artifacts/`.
  - [x] Ignore common model weight/file formats: `*.safetensors`, `*.bin`, `*.gguf`, `*.pt`, `*.pth`, `*.onnx`, `*.mlx`, `*.npz`.
  - [x] Ignore runtime logs and pid files: `*.log`, `*.pid`.
  - [x] Ignore local env files: `.env`, `.env.*`, while allowing committed examples such as `.env.example` if needed.

- [x] Document model artifact policy explicitly. (AC: 3, 4, 5, 6, 8)
  - [x] Add a section named `Git and Artifact Policy`.
  - [x] State: commit only docs, scripts, and lightweight config required to reproduce the setup.
  - [x] State: never commit Hugging Face cache directories, MLX cache directories, model weights, tokenizer downloads copied from cache, generated runtime files, or machine-local env files.
  - [x] State: a future machine must obtain model artifacts by running the documented commands, not by pulling them from git.

- [x] Verify the lightweight repo bootstrap from the original story scope. (Original AC: 1-8)
  - [x] Run `git status --short` and confirm only intended docs/scripts/gitignore files are tracked or modified.
  - [x] Run `git check-ignore` against representative artifact names, for example `model.safetensors`, `model.gguf`, `.cache/huggingface/hub/example`, and `.venv/bin/python`.
  - [x] If `mlx_lm` is installed locally, run `mlx_lm --help` or equivalent to confirm the command exists.
  - [x] Confirmed the original lightweight bootstrap did not download the model before the story was revised to require actual bring-up.

- [x] Add autonomous bring-up helpers for actual local prompting. (AC: 1, 6, 7, 8, 9)
  - [x] Add `scripts/prompt-qwen-mlx.sh` for a non-interactive prompt against the default model.
  - [x] Add `scripts/bring-up-qwen-mlx.sh` that checks `mlx_lm`, runs a short prompt to trigger/download/verify the model, starts `mlx_lm.server`, writes ignored runtime logs/pid files, and prints the local server URL.
  - [x] Update README and `docs/local-mlx-qwen.md` so the primary quickstart is the autonomous bring-up path, not only manual instructions.
  - [x] Keep the direct underlying `mlx_lm` commands visible in docs and scripts.

- [x] Install `mlx-lm` locally if it is missing. (AC: 6, 11)
  - [x] Check whether `mlx_lm`, `mlx_lm.chat`, and `mlx_lm.server` are available.
  - [x] If missing, run `uv tool install mlx-lm`.
  - [x] If `uv tool install mlx-lm` is unavailable or fails for non-network reasons, create an ignored local venv with `python3 -m venv .venv`, activate it, and run `python -m pip install mlx-lm`.
  - [x] Record the installed command path and `mlx_lm --help` or equivalent availability check in the Dev Agent Record.

- [x] Intentionally download and smoke-test the default Qwen model. (AC: 2, 3, 7, 8, 11)
  - [x] Confirm there is sufficient local disk space for roughly 17-20 GB plus cache overhead before starting the download.
  - [x] Run a non-interactive prompt command against `mlx-community/Qwen3-30B-A3B-4bit` to trigger model download and verify generation.
  - [x] Use a tiny prompt and limited token count so the verification is fast after download.
  - [x] Record the prompt command and a short response summary in the Dev Agent Record.

- [x] Start and verify server mode for final user prompting. (AC: 7, 8, 9, 11)
  - [x] Start `mlx_lm.server --model mlx-community/Qwen3-30B-A3B-4bit` in the background.
  - [x] Store runtime log and pid files under an ignored runtime path such as `artifacts/runtime/`.
  - [x] Verify the server with a minimal curl request to `http://127.0.0.1:8080/v1/chat/completions`.
  - [x] Leave the server running if verification succeeds, and record the server URL, pid file, and log file in the Dev Agent Record.
  - [x] If port `8080` is occupied, choose another available local port supported by `mlx_lm.server` and document the actual URL.

- [x] Verify git hygiene after actual model bring-up. (AC: 4, 5, 10)
  - [x] Run `git status --short` and confirm no downloaded weights, caches, logs, pid files, venv contents, or env files are tracked.
  - [x] Run `git check-ignore` against representative generated files, including `artifacts/runtime/qwen-mlx-server.log`, `artifacts/runtime/qwen-mlx-server.pid`, `model.safetensors`, `model.gguf`, `.cache/huggingface/hub/example`, and `.venv/bin/python`.
  - [x] Confirm only lightweight docs/scripts/story changes are intended for git.

## Dev Notes

### Context From Brainstorming

- Source session: `_bmad-output/brainstorming/brainstorm-local-open-weight-llm-runtime-and-mlx-model-selection-2026-06-30/.memlog.md`.
- User chose MLX over Ollama for this local setup.
- Conceptual model captured in the session: model weights are the downloaded files; MLX is the Apple Silicon-native runtime/inference layer; terminal/API commands are the interface.
- The selected model should be downloaded from the Hugging Face repo `mlx-community/Qwen3-30B-A3B-4bit`.
- The model artifacts are not a single conceptual "app"; they are repository files such as config/tokenizer files and sharded `safetensors` weight files.

### Technical Requirements

- Target machine: Apple Silicon, specifically M1 Max with 64 GB unified memory.
- Default runtime: `mlx-lm` using Apple MLX.
- Default model: `mlx-community/Qwen3-30B-A3B-4bit`.
- Coding model option: `mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit`.
- Expected default model footprint: approximately 17.2 GB for the MLX 4-bit repo; document practical disk expectation as roughly 17-20 GB plus cache overhead.
- License note: the default Qwen MLX model page identifies the license as Apache-2.0. Do not imply the repo owns the model; it only documents how to fetch it.
- Download source: Hugging Face Hub. By default, Hugging Face tooling commonly caches under the user's home cache, for example `~/.cache/huggingface/hub/`, unless environment variables such as `HF_HOME` or `HF_HUB_CACHE` are configured.
- This revised story is explicitly authorized to install `mlx-lm`, download the default model artifacts, run a real prompt, and start a local server. These actions are no longer out of scope for dev-story execution.
- The model download is large and network-dependent. If the download, install, or server startup fails, preserve the failure output and halt rather than marking the story complete.
- Prefer a non-interactive generation command for automation. If the installed `mlx-lm` exposes `mlx_lm.generate`, use a command equivalent to `mlx_lm.generate --model mlx-community/Qwen3-30B-A3B-4bit --prompt "Reply with one short sentence." --max-tokens 64`. If the installed version uses a different CLI shape, inspect `mlx_lm --help` / subcommand help and adapt while recording the exact command used.
- For final prompting, prefer leaving `mlx_lm.server` running locally and verified via the OpenAI-compatible `/v1/chat/completions` endpoint.

### File Structure Requirements

This is currently a minimal repo. Prefer a small structure:

```text
README.md                         # Short overview and quickstart, if created
docs/local-mlx-qwen.md            # Full setup guide, if README stays short
scripts/chat-qwen-mlx.sh          # Optional helper
scripts/prompt-qwen-mlx.sh        # Optional helper for one-shot prompts
scripts/serve-qwen-mlx.sh         # Optional helper
scripts/check-mlx-server.sh       # Optional helper
scripts/bring-up-qwen-mlx.sh      # Optional helper for install/check/download/server verification
.gitignore                        # Must protect model/runtime artifacts
```

Keep implementation lightweight. Do not introduce app frameworks, package managers, or services unless the user asks for a richer app later.

### Git And Artifact Policy

- Commit: documentation, small shell scripts, `.gitignore`, examples, and lightweight configuration.
- Do not commit: model weights, Hugging Face cache data, MLX cache data, generated logs, local virtual environments, local env files, or downloaded artifacts.
- If a helper script supports configurable cache location, default outside the repo or clearly warn users that in-repo cache folders are ignored.
- Never use git-lfs as a backdoor for this story. The user explicitly wants the model artifacts downloaded on each machine by executing the story instructions, not pushed to GitHub.

### Verification Guardrails

- `git check-ignore model.safetensors` should report that the file would be ignored.
- `git check-ignore model.gguf` should report ignored.
- `git check-ignore .cache/huggingface/hub/example` should report ignored.
- `git check-ignore .venv/bin/python` should report ignored.
- `git status --short` after implementation should show only intentional lightweight files.
- `git check-ignore artifacts/runtime/qwen-mlx-server.log` should report ignored.
- `git check-ignore artifacts/runtime/qwen-mlx-server.pid` should report ignored.
- Actual model download/run is now explicitly requested by this revised story. Perform it during dev-story execution, but never commit downloaded artifacts.

### References

- Brainstorming memlog: `_bmad-output/brainstorming/brainstorm-local-open-weight-llm-runtime-and-mlx-model-selection-2026-06-30/.memlog.md`
- MLX model repo: `https://huggingface.co/mlx-community/Qwen3-30B-A3B-4bit`
- Coding model repo: `https://huggingface.co/mlx-community/Qwen3-Coder-30B-A3B-Instruct-4bit`
- `mlx-lm` project: `https://github.com/ml-explore/mlx-lm`
- Hugging Face cache environment docs: `https://huggingface.co/docs/huggingface_hub/package_reference/environment_variables`

## Dev Agent Record

### Agent Model Used

GPT-5 Codex

### Debug Log References

- 2026-06-30: RED checks confirmed missing expected repo artifacts before implementation: `README.md`, `.gitignore`, and `scripts/chat-qwen-mlx.sh`.
- 2026-06-30: Added lightweight docs, helper scripts, and `.gitignore`; no model download commands were run.
- 2026-06-30: Verified ignore coverage with `git check-ignore model.safetensors model.gguf .cache/huggingface/hub/example .venv/bin/python`.
- 2026-06-30: Verified shell syntax with `sh -n` for all helper scripts.
- 2026-06-30: Verified helper scripts fail clearly when `mlx_lm.chat` or `mlx_lm.server` is not installed.
- 2026-06-30: `mlx_lm` / `mlx_lm.chat` not installed locally, so local command help check was not applicable.
- 2026-06-30: Added `scripts/prompt-qwen-mlx.sh` and `scripts/bring-up-qwen-mlx.sh`; updated README and `docs/local-mlx-qwen.md` so autonomous bring-up is the primary quickstart while direct `mlx_lm` commands remain visible.
- 2026-06-30: Confirmed pre-install command checks failed for `mlx_lm`, `mlx_lm.generate`, `mlx_lm.chat`, and `mlx_lm.server`; disk check showed 626 GiB available on the repo volume.
- 2026-06-30: Ran `uv tool install mlx-lm`; installed `mlx-lm==0.31.3`, `mlx==0.31.2`, and 18 executables under `/Users/shakir/.local/bin/`.
- 2026-06-30: Verified installed paths: `/Users/shakir/.local/bin/mlx_lm`, `/Users/shakir/.local/bin/mlx_lm.generate`, `/Users/shakir/.local/bin/mlx_lm.chat`, and `/Users/shakir/.local/bin/mlx_lm.server`.
- 2026-06-30: `mlx_lm --help` succeeded outside the sandbox and listed supported subcommands including `generate`, `chat`, and `server`.
- 2026-06-30: Ran `mlx_lm.generate --model mlx-community/Qwen3-30B-A3B-4bit --prompt "Reply with one short sentence." --max-tokens 64`; Hugging Face fetched 12 files, generation completed with 14 prompt tokens, 64 generated tokens, and 17.224 GB peak memory.
- 2026-06-30: Ran `scripts/bring-up-qwen-mlx.sh`; cached model fetch completed, prompt smoke test completed, and the helper verified one `POST /v1/chat/completions` response with HTTP 200.
- 2026-06-30: The command runner reaped the helper-started background child after script exit, so the final persistent server was launched with `launchctl submit` using `/Users/shakir/.local/bin/mlx_lm.server --model mlx-community/Qwen3-30B-A3B-4bit --host 127.0.0.1 --port 8080`.
- 2026-06-30: Verified persistent server process pid `54397` listening on `127.0.0.1:8080`; wrote `artifacts/runtime/qwen-mlx-server.pid` and used `artifacts/runtime/qwen-mlx-server.log`.
- 2026-06-30: Ran `scripts/check-mlx-server.sh`; `/v1/chat/completions` returned a response for model `mlx-community/Qwen3-30B-A3B-4bit` with `system_fingerprint` `0.31.3-0.31.2-macOS-26.5.1-arm64-arm-64bit-Mach-O-applegpu_g13s`.
- 2026-06-30: Verified shell syntax with `sh -n` for all helper scripts, including the new prompt and bring-up scripts.
- 2026-06-30: Verified ignore coverage with `git check-ignore artifacts/runtime/qwen-mlx-server.log artifacts/runtime/qwen-mlx-server.pid model.safetensors model.gguf .cache/huggingface/hub/example .venv/bin/python`.
- 2026-06-30: Verified `git status --short` showed only lightweight docs/scripts/story changes and no downloaded model weights, caches, logs, pid files, venv contents, or env files.
- 2026-06-30: Verified `git diff --check` passed.

### Completion Notes List

- Created a concise top-level README and full `docs/local-mlx-qwen.md` guide covering model selection, hardware target, install paths, chat mode, server mode, verification curl request, troubleshooting, and artifact policy.
- Added small executable helper scripts for chat, server startup, and server verification; scripts expose model/host overrides and do not hide the direct `mlx_lm` commands documented in the guide.
- Added `.gitignore` protection for local Python environments, Hugging Face/MLX caches, model weights, runtime files, and local env files.
- Confirmed the original lightweight bootstrap implementation used only docs/scripts/configuration and did not download model artifacts before this story was revised for actual bring-up.
- Added autonomous prompt and bring-up helpers for `mlx-community/Qwen3-30B-A3B-4bit`; the bring-up helper runs a short `mlx_lm.generate` prompt, starts `mlx_lm.server`, writes ignored runtime log/pid files, and verifies `/v1/chat/completions`.
- Installed `mlx-lm` with the preferred `uv tool install mlx-lm` path and confirmed the installed CLI command surface.
- Intentionally downloaded the default Qwen model from Hugging Face by running the required non-interactive prompt; generation completed successfully with 17.224 GB peak memory.
- Started and verified a local server at `http://127.0.0.1:8080`; final persistent process is pid `54397`, with runtime files in `artifacts/runtime/`.
- Confirmed git hygiene after real bring-up: generated runtime files and representative model/cache/env artifacts are ignored, and only lightweight docs/scripts/story files are intended for git.

### File List

- `.gitignore`
- `README.md`
- `docs/local-mlx-qwen.md`
- `scripts/chat-qwen-mlx.sh`
- `scripts/serve-qwen-mlx.sh`
- `scripts/check-mlx-server.sh`
- `scripts/prompt-qwen-mlx.sh`
- `scripts/bring-up-qwen-mlx.sh`
- `_bmad-output/implementation-artifacts/1-1-local-mlx-qwen-model-bootstrap.md`

### Change Log

- 2026-06-30: Implemented local MLX Qwen bootstrap documentation, helper scripts, artifact ignore rules, and verification notes.
- 2026-06-30: Revised story scope to require autonomous local install, intentional model download, prompt smoke test, server startup, server verification, and final prompt-ready state.
- 2026-06-30: Completed autonomous bring-up implementation, installed `mlx-lm`, downloaded and smoke-tested `mlx-community/Qwen3-30B-A3B-4bit`, verified local server mode, and validated git artifact hygiene.
