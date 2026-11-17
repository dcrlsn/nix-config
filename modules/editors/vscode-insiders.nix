{
  config,
  lib,
  pkgs,
  unstable ? pkgs,
  vars,
  ...
}:

let
  cfg = config.custom.editors.vscode-insiders;

  vscode-insiders =
    (unstable.vscode.override {
      isInsiders = true;
    }).overrideAttrs
      (oldAttrs: rec {
        pname = "vscode-insiders";
        version = "latest";
        src = pkgs.fetchurl {
          name = "VSCode_latest_linux-x64.tar.gz";
          url = "https://update.code.visualstudio.com/latest/linux-x64/insider";
          hash = "sha256-EWaNRlA2hueyjmIFn7Nt86vm23+/7JmWlMxho8F+NEM=";
        };
        buildInputs = oldAttrs.buildInputs;
      });

  tokyoNightExt = pkgs.vscode-extensions.enkia.tokyo-night;
  nixIdeExt = pkgs.vscode-extensions.jnoortheen.nix-ide;

  defaultSettingsFile = pkgs.writeText "vscode-insiders-defaults.json" (builtins.toJSON {
    "workbench.colorTheme" = "Tokyo Night";
    "editor.fontFamily" = "'FiraCode Nerd Font', 'Fira Code', monospace";
    "editor.fontLigatures" = true;
    "terminal.integrated.fontFamily" = "'FiraCode Nerd Font', 'Fira Code', monospace";
    "editor.semanticHighlighting.enabled" = false;
    "editor.semanticTokenColorCustomizations" = {
      "[Tokyo Night]" = { "enabled" = false; };
      "[Tokyo Night Storm]" = { "enabled" = false; };
      "[Tokyo Night Light]" = { "enabled" = false; };
    };
  });
in
{
  options.custom.editors.vscode-insiders = {
    enable = lib.mkEnableOption "Visual Studio Code Insiders editor";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      vscode-insiders
    ];

    environment.shellAliases = {
      codei = "code-insiders";
    };

    home-manager.users.${vars.user} = { lib, ... }: {
      home.file = {
        ".vscode-insiders/extensions/${tokyoNightExt.vscodeExtUniqueId}".source =
          "${tokyoNightExt}/share/vscode/extensions/${tokyoNightExt.vscodeExtUniqueId}";
        ".vscode-insiders/extensions/${nixIdeExt.vscodeExtUniqueId}".source =
          "${nixIdeExt}/share/vscode/extensions/${nixIdeExt.vscodeExtUniqueId}";
      };

      home.activation.setVSCodeInsidersSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        SETTINGS_DIR="$HOME/.config/Code - Insiders/User"
        SETTINGS_FILE="$SETTINGS_DIR/settings.json"
        $DRY_RUN_CMD mkdir -p "$SETTINGS_DIR"
        if [ -L "$SETTINGS_FILE" ]; then
          $DRY_RUN_CMD rm -f "$SETTINGS_FILE"
        fi
        if [ ! -f "$SETTINGS_FILE" ]; then
          $DRY_RUN_CMD cp "${defaultSettingsFile}" "$SETTINGS_FILE"
        else
          TMP_FILE=$(mktemp)
          ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$SETTINGS_FILE" "${defaultSettingsFile}" > "$TMP_FILE" && mv "$TMP_FILE" "$SETTINGS_FILE"
        fi
        $DRY_RUN_CMD chmod 644 "$SETTINGS_FILE"
      '';
    };
  };
}
