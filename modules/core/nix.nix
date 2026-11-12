{
  inputs,
  config,
  lib,
  pkgs,
  vars,
  ...
}:

lib.mkIf config.custom.core.enable {
  nix = {
    settings = {
      auto-optimise-store = true;

      # Binary Cache Substituters
      substituters = [
        "https://cache.nixos.org?priority=10"
        "https://attic.farumazu.la/main?priority=41"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "main:GCTMsVDeuj8jYbHZBDl7GH6y8VL2TPi2RfPaKCrdjfc="
      ];

      # Fast timeout: When off-network, fail fast in 5s and fall back without hanging
      connect-timeout = 5;
      fallback = true;

      # Allow wheel users and root to manage store substitutions
      trusted-users = [
        "root"
        "@wheel"
      ];

    };

    gc = {
      automatic = true;
      dates = "weekly";
    };
    registry.nixpkgs.flake = inputs.nixpkgs;
    extraOptions = ''
      experimental-features = nix-command flakes
      keep-outputs          = true
      keep-derivations      = true
    '';
  };

  systemd.user.services.attic-watch-store = {
    description = "Attic Nix Store Watcher";
    wantedBy = [ "default.target" ];
    after = [ "network-online.target" ];
    restartIfChanged = false;
    unitConfig = {
      ConditionPathExists = "%h/.config/attic/config.toml";
    };
    serviceConfig = {
      ExecStart = "${pkgs.attic-client}/bin/attic watch-store homelab:main";
      Restart = "always";
      RestartSec = "15s";
    };
  };

  nixpkgs.flake = {
    setFlakeRegistry = false;
    setNixPath = false;
  };

  system = {
    stateVersion = "25.11";
  };
}
