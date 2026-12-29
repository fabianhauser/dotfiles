{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkIf;
  cfg = config.dotfiles.desktop;
  lock = "${pkgs.swaylock}/bin/swaylock --hide-keyboard-layout --daemonize --show-failed-attempts --color=000000";
  idleCmd = action: ''${pkgs.sway}/bin/swaymsg "output * dpms ${action}"'';
in
{
  config = mkIf cfg.enable {
    services.swayidle = {
      enable = true;
      systemdTargets = [ "sway-session.target" ];
      timeouts = [
        {
          timeout = 630;
          command = lock;
        }
        {
          timeout = 600;
          command = idleCmd "off";
          resumeCommand = idleCmd "on";
        }
        {
          timeout = 1800;
          command = "${pkgs.systemd}/bin/systemctl suspend";
        }
      ];
      events = {
        inherit lock;
        before-sleep = lock;
      };
    };
  };
}
