{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.toolchains = {
    enable = lib.mkEnableOption "Language toolchains (Go, Node.js, Python, Rust)";
  };

  config = lib.mkIf config.custom.toolchains.enable {
    environment.systemPackages = with pkgs; [
      go
      nodejs
      python3
      uv
      rustc
      cargo
    ];
  };
}

