{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.programs.wl-clipboard = {
    enable = lib.mkEnableOption "wl-clipboard Wayland clipboard utilities";
  };

  config = lib.mkIf config.custom.programs.wl-clipboard.enable {
    environment.systemPackages = with pkgs; [
      wl-clipboard
    ];
  };
}
