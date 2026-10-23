{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.programs.vesktop = {
    enable = lib.mkEnableOption "Vesktop Discord client";
  };

  config = lib.mkIf config.custom.programs.vesktop.enable {
    environment.systemPackages = with pkgs; [
      vesktop
    ];
  };
}
