{
  programs.opencode = {
    mutableSettings = true;
    validateFiles = {
      cli = true;
      config = true;
    };
    cli = {
      theme.name = "gruvbox";
      cursor.style = "line";
      cursor.blinking = false;
      session.sidebar = "hide";
      tabs.mode = "off";
    };
    settings = {
      model = "opencode/deepseek-v4.1-flash-free";
      update = "disable";
      websearch.provider = "random";
    };
  };
}
