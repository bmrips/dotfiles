{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.slack;

  minimizedSlack =
    let
      desktopFile = "slack.desktop";
    in
    pkgs.runCommandLocal desktopFile { } ''
      substitute \
        ${cfg.package}/share/applications/${desktopFile} $out \
        --replace-fail \
        'Exec=${lib.getExe cfg.package} -s %U' \
        'Exec=${lib.getExe cfg.package} --silent --startup %U'
    '';
in
{

  options.programs.slack = {
    enable = lib.mkEnableOption "Slack";
    package = lib.mkPackageOption pkgs "slack" { nullable = true; };
    autostart = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether Slack starts automatically on login.";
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

    xdg.autostart.entries = lib.mkIf cfg.autostart [ minimizedSlack ];
  };

}
