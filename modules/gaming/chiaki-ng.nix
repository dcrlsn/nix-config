{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.gaming.chiaki-ng = {
    enable = lib.mkEnableOption "chiaki-ng PlayStation Remote Play client";
  };

  config = lib.mkIf config.custom.gaming.chiaki-ng.enable {
    environment.systemPackages = with pkgs; [
      chiaki-ng
    ];
  };
}
