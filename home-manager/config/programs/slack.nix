{ config, lib, ... }:

{
  programs.slack.autostart = config.xdg.autostart.enable;

  programs.plasma = lib.mkIf config.programs.slack.enable {
    configFile.plasmanotifyrc."Applications/slack".ShowInHistory = false;
    window-rules = [
      {
        description = "Slack";
        match.window-class = {
          match-whole = false;
          value = "slack";
        };
        apply = {
          maximizehoriz = false;
          maximizevert = false;
          placement.apply = "force";
          placement.value = 5;
        };
      }
    ];
  };
}
