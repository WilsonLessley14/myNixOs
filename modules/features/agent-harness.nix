{ inputs, lib, ... }:

let
  agentPackages = pkgs: with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
    pi
    claude-code
  ];

  orchestratorTools = lib.concatStringsSep "," [
    "read" "grep" "find" "ls" "bash"
    "spec_load"
    "builder_run" "builder_message" "builder_status" "builder_kill"
    "reviewer_run"
  ];
in {
  flake.nixosModules.agent-harness = { pkgs, ... }: {
    imports = [ inputs.pi-orchestrator.nixosModules.pi-orchestrator ];

    environment.systemPackages = agentPackages pkgs;
  };

  flake.modules.darwin.agent-harness = { pkgs, ... }: let
    piBin = "${inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi}/bin/pi";
    # `pi-implement [SPEC]` — launch the orchestrator session with exactly the
    # allowed tool set and immediately run /implement on the given spec
    # (default SPEC.md). This is the single controlled entry point for the
    # orchestrator flow so the tool flags can't drift.
    piImplement = pkgs.writeShellScriptBin "pi-implement" ''
      spec="''${1:-SPEC.md}"
      if [ ! -f "$spec" ]; then
        echo "pi-implement: no spec file at '$spec' (pass a path, or run from a dir with SPEC.md)" >&2
        exit 1
      fi
      exec ${piBin} --tools ${orchestratorTools} "/implement $spec"
    '';
    # `update-llm` — newest llama.cpp, llamactl and MLX, then restart and test.
    # Only flake.lock changes, so rolling back is restoring that file.
    updateLlm = pkgs.writeShellApplication {
      name = "update-llm";
      text = ''
        cd "$HOME/myNixOs"
        host=macbookProM1
        if ! git diff --quiet HEAD -- flake.lock; then
          echo "update-llm: flake.lock has uncommitted changes; commit or restore it first" >&2
          exit 1
        fi

        nix flake update nixpkgs-llm llamactl
        if git diff --quiet HEAD -- flake.lock; then
          echo "llama.cpp and llamactl are already up to date"
        else
          if ! nix build --no-link ".#darwinConfigurations.$host.system"; then
            git restore flake.lock
            echo "update-llm: build failed; flake.lock restored, nothing changed" >&2
            exit 1
          fi
          sudo darwin-rebuild switch --flake ".#$host"
        fi

        if [ -d "$HOME/.config/llamactl/mlx" ]; then
          llamactl mlx-update
        fi

        if llamactl restart && llamactl check; then
          echo "To keep it:   git commit -m 'chore(flake): update llm runtime' flake.lock"
        else
          echo "update-llm: the updated runtime failed its check" >&2
          failed=1
        fi
        echo "To roll back: git restore flake.lock && sudo darwin-rebuild switch --flake .#$host"
        echo "              (MLX: see 'Updating' in the llamactl README)"
        exit "''${failed:-0}"
      '';
    };
  in {
    imports = [
      inputs.pi-orchestrator.modules.darwin.pi-orchestrator
      inputs.llamactl.modules.darwin.llamactl
    ];

    environment.systemPackages = agentPackages pkgs ++ [ piImplement updateLlm ];
  };
}
