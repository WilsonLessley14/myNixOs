{

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";

    llm-agents.url = "github:numtide/llm-agents.nix";

    # updates to this require the flow:
    # 
    # # in ~/myNixOs
    # nix flake update ppi-orchestrator
    # sudo darwin-rebuild switch --flake .#{host}
    # # this symlinks the ppi-orchestrator tools to ~/.pi 
    # pi-orchestrator-setup
    pi-orchestrator.url = "git+ssh://git@github.com/WilsonLessley14/pi-orchestrator.git";

    # llamactl manages local models, llama-server flags and the server.
    # nixpkgs-llm only supplies llama.cpp and llamactl's own dependencies, so the
    # runtime can move without the rest of the system. Update both: `update-llm`.
    nixpkgs-llm.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    llamactl.url = "github:WilsonLessley14/llamactl";
    llamactl.inputs.nixpkgs.follows = "nixpkgs-llm";
    llamactl.inputs.flake-parts.follows = "flake-parts";

    nvf.url = "github:notashelf/nvf";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # rlc is a leet code practice tool
    rlc.url = "github:WilsonLessley14/Rust-Leet-Code";

    personal-kanban.url = "github:WilsonLessley14/personal-kanban";
  };

  # Import all .nix files from current directory except flake.nix recursively
  outputs = inputs: let
    inherit (inputs.nixpkgs) lib;
    inherit (lib.fileset) toList fileFilter;

    isNixModule = file:
      file.hasExt "nix"
      && file.name != "flake.nix"
      && !lib.hasPrefix "_" file.name;

    importTree = path:
      toList (fileFilter isNixModule path);

    mkFlake = inputs.flake-parts.lib.mkFlake {inherit inputs;};
  in
    mkFlake {imports = importTree ./.;};
}
