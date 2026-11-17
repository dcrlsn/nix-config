{
  inputs,
  config,
  lib,
  pkgs,
  vars,
  ...
}:

let
  cfg = config.custom.editors.antigravity;
  antigravityPkgs = inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system};
  baseAppPkg =
    if cfg.useFHS then
      antigravityPkgs.google-antigravity
    else
      antigravityPkgs.google-antigravity-no-fhs;
  idePkg =
    if cfg.useFHS then
      antigravityPkgs.google-antigravity-ide
    else
      antigravityPkgs.google-antigravity-ide-no-fhs;
  tokyoNightExt = pkgs.vscode-extensions.enkia.tokyo-night;

  defaultSettingsFile = pkgs.writeText "antigravity-defaults.json" (builtins.toJSON {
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
  options.custom.editors.antigravity = {
    enable = lib.mkEnableOption "Google Antigravity 2 (Base App, IDE, and CLI)";

    useFHS = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to use the standard FHS sandbox environment or auto-patchelfed non-FHS package for the GUI apps.";
    };

    enableIde = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include Antigravity IDE (antigravity-ide).";
    };

    enableCli = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include Antigravity CLI (agy).";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      baseAppPkg
    ]
    ++ lib.optional cfg.enableIde idePkg
    ++ lib.optional cfg.enableCli antigravityPkgs.google-antigravity-cli;

    environment.shellAliases = lib.mkIf cfg.enableCli {
      anti = "antigravity-ide";
    };

    home-manager.users.${vars.user} = { lib, ... }: lib.mkMerge [
      {
        xdg.configFile."autostart/antigravity.desktop".source =
          "${baseAppPkg}/share/applications/antigravity.desktop";

        programs.plasma.window-rules = lib.mkIf config.custom.desktops.kde.enable [
          {
            description = "Start Antigravity minimized";
            match.window-class = {
              value = "Antigravity";
              type = "substring";
            };
            apply.minimize = {
              value = true;
              apply = "initially";
            };
          }
        ];
      }
      (lib.mkIf cfg.enableIde {
        home.file = {
          ".antigravity-ide/extensions/${tokyoNightExt.vscodeExtUniqueId}".source =
            "${tokyoNightExt}/share/vscode/extensions/${tokyoNightExt.vscodeExtUniqueId}";
        };

        home.activation.setAntigravitySettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          for SETTINGS_DIR in "$HOME/.antigravity-ide/User" "$HOME/.config/Antigravity IDE/User"; do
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
          done
        '';
      })
    ];
  };
}
