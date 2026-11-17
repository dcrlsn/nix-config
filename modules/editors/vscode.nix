{
  config,
  lib,
  pkgs,
  unstable ? pkgs,
  vars,
  ...
}:

let
  defaultSettingsFile = pkgs.writeText "vscode-defaults.json" (builtins.toJSON {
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
  options.custom.editors.vscode = {
    enable = lib.mkEnableOption "Visual Studio Code editor";
  };

  config = lib.mkIf config.custom.editors.vscode.enable {
    home-manager.users.${vars.user} = { lib, ... }: {
      programs.vscode = {
        enable = true;
        package = unstable.vscode;
        mutableExtensionsDir = true;
        profiles.default = {
          extensions = [
            pkgs.vscode-extensions.enkia.tokyo-night
            pkgs.vscode-extensions.jnoortheen.nix-ide
          ];
        };
      };

      home.activation.setVSCodeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        SETTINGS_DIR="$HOME/.config/Code/User"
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

