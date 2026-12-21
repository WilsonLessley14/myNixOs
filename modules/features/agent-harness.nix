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
  in {
    imports = [
      inputs.pi-orchestrator.modules.darwin.pi-orchestrator
      inputs.llamactl.modules.darwin.llamactl
    ];

    environment.systemPackages = agentPackages pkgs ++ [ piImplement ];
  };
}
