{
  ...
}:

{
  imports = [
    ./applications.nix
    ./boot.nix
    ./secure-boot-measured.nix
    ./unfree.nix
    ./users.nix
  ];

  console.useXkbConfig = true;
  i18n.defaultLocale = "en_US.UTF-8";

  # Package management
  nix = {
    settings = {
      trusted-users = [
        "root"
        "@wheel"
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "monthly";
      options = "--delete-older-than 60d";
    };
  };

  # Network services
  networking.networkmanager.enable = true;

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };
}
