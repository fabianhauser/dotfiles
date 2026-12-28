{
  pkgs,
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.dotfiles.desktop.enable {
    environment.systemPackages = with pkgs; [
      freetype
      lxappearance
      sound-theme-freedesktop

      qt5.qtwayland # Required for qt applications
    ];
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
    environment.sessionVariables.DO_NOT_TRACK = "1";

    programs = {
      evolution = {
        enable = true;
        #plugins = [ pkgs.evolution-ews ];
      };

      sway.enable = true;
    };

    services.gnome = {
      # TODO: Do this manually and not all at once.
      core-apps.enable = true;

      gnome-online-accounts.enable = true;
      gnome-remote-desktop.enable = true;
      sushi.enable = false;
    };

    # Harmonize Qt5 application style and also make them use the portal for file chooser dialog.
    qt = {
      enable = lib.mkDefault true;
      platformTheme = lib.mkDefault "gnome";
      style = lib.mkDefault "adwaita";
    };

    # Needed for themes and backgrounds
    environment.pathsToLink = [
      "/share" # TODO: https://github.com/NixOS/nixpkgs/issues/47173
    ];

    # GVFS
    services.gvfs.enable = true;

    # Flatpak
    services.flatpak.enable = true;
  };
}
