{
  config,
  lib,
  pkgs,
  ...
}:

let
  openscadLibraries = [
    pkgs.openscadPackages.bosl2
  ];
  openscadPath = lib.makeSearchPath "share/openscad/libraries" openscadLibraries;

  openscad-wrapped = pkgs.symlinkJoin {
    name = "openscad-unstable-with-packages-${pkgs.openscad-unstable.version}";
    paths = [ pkgs.openscad-unstable ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/openscad
      makeWrapper ${pkgs.openscad-unstable}/bin/openscad $out/bin/openscad \
        --prefix OPENSCADPATH : "${openscadPath}"
    '';
    meta = pkgs.openscad-unstable.meta;
  };
in
{
  options.custom.programs.openscad = {
    enable = lib.mkEnableOption "OpenSCAD";
  };

  config = lib.mkIf config.custom.programs.openscad.enable {
    environment = {
      systemPackages = [
        openscad-wrapped
      ];
      sessionVariables = {
        OPENSCADPATH = openscadPath;
      };
    };
  };
}
