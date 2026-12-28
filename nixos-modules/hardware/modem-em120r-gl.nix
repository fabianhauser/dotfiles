{
  lib,
  config,
  inputs,
  ...
}:
{

  options.dotfiles.hardware.modem-em120r-gl.enable = lib.mkEnableOption "Enable EM120R GL Support";

  config = lib.mkIf config.dotfiles.hardware.modem-em120r-gl.enable {
    networking.modemmanager.fccUnlockScripts =
      let
        package = inputs.fcc-unlock.packages.${config.nixpkgs.hostPlatform.system}.default;
      in
      [
        {
          id = "1eac:1001";
          path = "${package}/bin/fcc-unlock";
        }
      ];
  };
}
