{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.signal-desktop;
  json = pkgs.formats.json { };
in
{

  options.programs.signal-desktop = {
    enable = lib.mkEnableOption "Signal Desktop";
    package = lib.mkPackageOption pkgs "signal-desktop" { nullable = true; };
    autostart = lib.mkOption {
      description = "Whether Signal Desktop starts automatically on login.";
      default = false;
      type = lib.types.bool;
    };
    config = lib.mkOption {
      description = ''
        Configuration; is merged into {file}`$XDG_CONFIG_HOME/Signal/config.json`.
      '';
      example = {
        mediaPermissions = true;
        mediaCameraPermissions = true;
      };
      default = { };
      inherit (json) type;
    };
    ephemeralConfig = lib.mkOption {
      description = ''
        Ephemeral configuration; is merged into {file}`$XDG_CONFIG_HOME/Signal/ephemeral.json`.
      '';
      example.system-tray-setting = "MinimizeToAndStartInSystemTray";
      default = { };
      inherit (json) type;
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.autostart -> config.xdg.autostart.enable;
        message = ''
          {option}`xdg.autostart.enable` has to be enabled in order for
          {option}`programs.slack.autostart` to be effective.
        '';
      }
      {
        assertion = cfg.autostart -> cfg.package != null;
        message = ''
          {option}`programs.slack.autostart` requires {option}`programs.slack.package` to be
          non-null for the installation of the desktop entry.
        '';
      }
    ];

    home.packages = [ cfg.package ];

    xdg.autostart.entries = lib.mkIf cfg.autostart [
      "${cfg.package}/share/applications/signal.desktop"
    ];

    home.file' =
      lib.optionalAttrs (cfg.config != { }) {
        "${config.xdg.configHome}/Signal/config.json" = {
          type = "json";
          sources = [ (json.generate "signal-config.json" cfg.config) ];
        };
      }
      // lib.optionalAttrs (cfg.ephemeralConfig != { }) {
        "${config.xdg.configHome}/Signal/ephemeral.json" = {
          type = "json";
          sources = [ (json.generate "signal-ephemeral.json" cfg.ephemeralConfig) ];
        };
      };
  };

}
