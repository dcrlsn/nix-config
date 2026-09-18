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
        "main:AqeYvOiw9E5ZlrjEV85R3doPMWWcMFjUtLeB5nf3k90="
      ];

      # Fast timeout: When off-network, fail fast in 5s and fall back without hanging
      connect-timeout = 5;
      fallback = true;

      # Allow wheel users and root to manage store substitutions
      trusted-users = [
        "root"
        "@wheel"
      ];

      # Automatic cache upload after local builds
      post-build-hook = pkgs.writeShellScript "attic-post-build-hook" ''
        set -f # disable globbing

        # 1. Quick probe (2s timeout).
        # If attic.farumazu.la is unreachable (e.g. laptop off home network), exit immediately with 0.
        if ! ${pkgs.curl}/bin/curl -s --connect-timeout 2 -m 2 -k https://attic.farumazu.la/ -o /dev/null 2>/dev/null; then
          exit 0
        fi

        # 2. Locate Attic client credentials
        if [ -f "/home/${vars.user}/.config/attic/config.toml" ]; then
          export XDG_CONFIG_HOME="/home/${vars.user}/.config"
        elif [ -f "/root/.config/attic/config.toml" ]; then
          export XDG_CONFIG_HOME="/root/.config"
        elif [ -f "/etc/nix/attic.toml" ]; then
          export XDG_CONFIG_HOME="/etc/nix"
        else
          exit 0
        fi

        # 3. Push newly built paths (guaranteed not to fail the build)
        if [ -n "$OUT_PATHS" ]; then
          ${pkgs.attic-client}/bin/attic push homelab:main $OUT_PATHS 2>/dev/null || true
        fi

        exit 0
      '';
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

  nixpkgs.flake = {
    setFlakeRegistry = false;
    setNixPath = false;
  };

  system = {
    stateVersion = "25.11";
  };
}
