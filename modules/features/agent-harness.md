# agent-harness

Installs the coding agent tooling. It only imports and installs things.

| | NixOS | macOS (nix-darwin) |
|---|---|---|
| `pi`, `claude-code` (from `llm-agents.nix`) | yes | yes |
| `pi-orchestrator` | yes | yes |
| `pi-implement [SPEC]` | no | yes |
| `llamactl` and local inference | no | yes |
| `update-llm` | no | yes |

Local models, `llama-server` flags and the server belong to
[`llamactl`](https://github.com/WilsonLessley14/llamactl), not to this repo.
See its README.

## First-time setup on macOS

```bash
llamactl pull https://huggingface.co/unsloth/Qwen3.6-27B-GGUF/resolve/main/Qwen3.6-27B-Q8_0.gguf
llamactl setup-harness   # point pi at the local server
llamactl start
pi                       # /model -> llama-cpp -> local
```

## Updating the model runtime

`update-llm` moves llama.cpp, `llamactl` and MLX to their newest versions,
rebuilds, restarts the server and checks that a tool call works. It leaves the
rest of the system alone, and prints how to keep or undo the update. It stops
any request that is running.
