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
    };
    settings = {
      update = "disable";
      websearch.provider = "random";
    };
  };
}
