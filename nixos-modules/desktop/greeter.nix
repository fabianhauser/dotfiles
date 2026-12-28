{ lib, config, ... }:
{
  config = lib.mkIf config.dotfiles.desktop.enable {
    services.displayManager = {
      defaultSession = "sway";
      gdm = {
        enable = true;
      };
    };

    services.xserver = {
      enable = true;
      # TODO: Extract i18n
      xkb.layout = "us(altgr-intl)";

      updateDbusEnvironment = true;
    };
  };
}
