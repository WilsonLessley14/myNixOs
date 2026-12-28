{ self, inputs, ... }: {

  perLinux = { pkgs, lib, self', ... }: {
    packages.myNiri = inputs.wrapper-modules.wrappers.niri.wrap {
      inherit pkgs;
      settings = {
        spawn-at-startup = [ (lib.getExe self'.packages.myNoctalia) ];

        input.keyboard = {
          xkb = {
            layout = "us";
            variant = "colemak";
          };
        };

        layout = {
          gaps = 5;
          focus-ring = {
            width = 1.5;
          };
        };

        window-rule = {
          geometry-corner-radius = 12;
          clip-to-geometry = true;

          opacity = 1.0;
          draw-border-with-background = false;
        };

        outputs = {
          "HDMI-A-2" = {
            transform = "90";
            position = _: {
              props = { x = 2560; y = -240; };
            };
          };

          "DP-4" = {
            position = _: {
              props = { x = 0; y = 0; };
            };
            focus-at-startup = _: {};
          };
        };

        binds = {
          "Mod+S".spawn-sh = "${lib.getExe self'.packages.myNoctalia} ipc call launcher toggle";
          "Mod+Return".spawn-sh = lib.getExe pkgs.ghostty;
          "Mod+B".spawn-sh = lib.getExe pkgs.brave;
          "Ctrl+Q".close-window = _: {};

          "Print".spawn-sh = "flameshot gui";
          "Mod+Shift+S".spawn-sh = "flameshot gui --clipboard --accept-on-select";

          "Ctrl+L".focus-column-right-or-first = _: {};
          "Ctrl+H".focus-column-left-or-last = _: {};
          "Ctrl+K".focus-workspace-up = _: {};
          "Ctrl+J".focus-workspace-down = _: {};

          "Ctrl+Shift+L".move-column-right = _: {};
          "Ctrl+Shift+H".move-column-left = _: {};
          "Ctrl+Shift+K".move-column-to-workspace-up = _: {};
          "Ctrl+Shift+J".move-column-to-workspace-down = _: {};

          "Ctrl+Left".spawn-sh = "niri msg action move-floating-window -x -5";
          "Ctrl+Right".spawn-sh = "niri msg action move-floating-window -x +5";
          "Ctrl+Up".spawn-sh = "niri msg action move-floating-window -y -5";
          "Ctrl+Down".spawn-sh = "niri msg action move-floating-window -y +5";

          "Ctrl+Alt+Left".set-window-width = "-5%";
          "Ctrl+Alt+Right".set-window-width = "+5%";
          "Ctrl+Alt+Up".set-window-height = "+5%";
          "Ctrl+Alt+Down".set-window-height = "-5%";
        };
      };
    };
  };

  flake.nixosModules.myNiri = { ... }: {
    programs.niri = {
      enable = true;
      package = self.packages."x86_64-linux".myNiri;
    };
  };
}
