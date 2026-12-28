{
  config,
  pkgs,
  ...
}:
{

  imports = [
    ./ecc-memory.nix
    ./amd-desktop.nix
    ./modem-em120r-gl.nix
    ./thinkpad-x1-gen9.nix
    ./thinkpad-x1-gen13.nix
    ./printing.nix
  ];

  # Enable touchpad support.
  services.libinput.enable = true;

  services.fwupd.enable = true;
  services.fprintd.enable = false;

  services.blueman.enable = true;

  # Enable sound.

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        intel-compute-runtime
        intel-media-driver
        libvdpau-va-gl
        libva-vdpau-driver
      ];

    };
    acpilight.enable = true;
    bluetooth.enable = true;
    logitech.wireless.enable = true;
  };

  programs.solaar.enable = true;

  nixpkgs.overlays = [
    (_final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_pyFinal: pyPrev: {
          hid-parser = pyPrev.hid-parser.overridePythonAttrs {
            postPatch = ''
              substituteInPlace pyproject.toml \
                --replace-fail "'flit_core >=3.2,<4'" "'flit_core'"
            '';
          };
        })
      ];
    })
  ];

  services.hardware.bolt.enable = true;
  services.udisks2.enable = true;
  services.upower.enable = config.powerManagement.enable;

}
