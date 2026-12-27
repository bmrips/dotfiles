{ config, lib, ... }:

{
  programs.zapfast = {
    mutableSettings = true;
    settings.check_for_updates = false;
  };

  programs.plasma.window-rules = lib.mkIf config.programs.zapfast.enable [
    {
      description = "ZapFast";
      match.window-class = {
        match-whole = false;
        value = "zapfast";
      };
      apply = {
        maximizehoriz = false;
        maximizevert = false;
        placement.apply = "force";
        placement.value = 5;
        size.value = "780,556";
      };
    }
  ];
}
