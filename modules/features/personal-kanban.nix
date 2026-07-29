{ inputs, ... }:  {
  flake.nixosModules.personal-kanban = {
    imports = [ inputs.personal-kanban.nixosModules.default ];
    programs.kanban.enable = true;
  };
}
