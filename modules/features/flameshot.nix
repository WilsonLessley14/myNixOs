{ self, inputs, ... }: {
  flake.nixosModules.flameshot = { pkgs, ... }: let
    # Linked from the read-only store: changes made in Flameshot's settings
    # dialog won't persist, so edit them here.
    configFile = (pkgs.formats.ini { }).generate "flameshot.ini" {
      General = {
        savePath = "/home/wilson/Pictures/Screenshots";
        savePathFixed = true;
        saveAsFileExtension = ".png";

        disabledTrayIcon = true;
        showStartupLaunchMessage = false;
        showDesktopNotification = true;
        showAbortNotification = false;
        showHelp = true;
        showSidePanelButton = true;

        drawColor = "#ff0000";
      };
    };
  in {
    environment.systemPackages = [ pkgs.flameshot ];

    # Create parent dirs ourselves so tmpfiles doesn't make them root-owned.
    systemd.tmpfiles.rules = [
      "d  /home/wilson/.config/flameshot     0755 wilson users - -"
      "d  /home/wilson/Pictures             0755 wilson users - -"
      "d  /home/wilson/Pictures/Screenshots 0755 wilson users - -"
      "L+ /home/wilson/.config/flameshot/flameshot.ini - - - - ${configFile}"
    ];
  };
}
