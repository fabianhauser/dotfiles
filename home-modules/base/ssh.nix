{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*.backplane.net.qo.is" = {
        ProxyJump = "fhauser@lindberg.riedbach-ext.net.qo.is";
      };
    };
  };
}
