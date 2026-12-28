{ inputs, pkgs, ... }:
{
  imports = [ inputs.disko.nixosModules.disko ];

  services.btrfs.autoScrub.enable = true;

  boot.supportedFilesystems = [
    "ntfs"
    "exfat"
    "cifs"
  ];

  environment.systemPackages = with pkgs; [
    # Filesystem & Disk Utilities
    samba
    keyutils # required for cifs kerberos auth
    sshfs-fuse
    hdparm
    smartmontools
    parted
    usbutils
  ];
}
