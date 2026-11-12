{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.shell.eza = {
    enable = lib.mkEnableOption "Eza modern replacement for ls";
  };

  config = lib.mkIf config.custom.shell.eza.enable {
    environment.systemPackages = with pkgs; [
      eza
    ];

    environment.shellAliases = {
      ls = "eza --icons";
      ll = "eza -l --icons --git";
      la = "eza -la --icons --git";
      lt = "eza --tree --icons";
    };
  };
}

