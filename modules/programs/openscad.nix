{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.programs.openscad = {
    enable = lib.mkEnableOption "OpenSCAD";
  };

  config = lib.mkIf config.custom.programs.openscad.enable {
    environment.systemPackages = with pkgs; [
      openscad
    ];
  };
}
