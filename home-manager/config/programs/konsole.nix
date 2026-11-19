{
  config,
  lib,
  pkgs,
  ...
}:

let
  smartly-sized-konsole = pkgs.defaults.writeShellApplication {
    name = "smartly-sized-konsole";
    derivationArgs = {
      allowSubstitutes = false;
      preferLocalBuild = true;
    };
    runtimeInputs = with pkgs; [
      gnused
      jaq
      kdePackages.konsole
      kdePackages.kscreen
    ];
    text =
      let
        # Interpolate binaries directly instead of listing them binaries in
        # `runtimeInputs` since they otherwise leak into the shell.
        jaq = lib.getExe pkgs.jaq;
        konsole = lib.getExe pkgs.kdePackages.konsole;
        kscreenctl = "${pkgs.kdePackages.kscreen}/bin/kscreenctl";
        kscreen-console = "${pkgs.kdePackages.kscreen}/bin/kscreen-console";
        sed = lib.getExe pkgs.gnused;
      in
      /* bash */ ''
        background=''${1-Dark}
        active_screen="$(${kscreenctl} active-output get-name)"

        # shellcheck disable=SC2016
        compute_suffix='
          .outputs[]
          | select(.name == $screen)
          | .size.height / .sizeMM.height # compute the DPI
          | if . <= 4 then "-10pt" else "" end
        '

        suffix="$(
          ${kscreen-console} json |
            ${sed} -n '/^{/,$p' | # skip everything before the JSON document
            ${jaq} -r "$compute_suffix" --arg screen "$active_screen"
        )"

        exec -a "$0" ${konsole} --profile "$background$suffix"
      '';
  };

  mkColorScheme =
    darkness:
    pkgs.base16.asRgbCodes (pkgs.gruvbox_material.scheme darkness) rec {
      background = "base00";
      foreground = "base05";
      black.normal = background;
      black.intense = "base03";
      white.normal = "base06";
      white.intense = "base07";
      red.normal = "base08";
      red.intense = "base12";
      yellow.normal = "base0A";
      yellow.intense = "base13";
      green.normal = "base0B";
      green.intense = "base14";
      cyan.normal = "base0C";
      cyan.intense = "base15";
      blue.normal = "base0D";
      blue.intense = "base16";
      magenta.normal = "base0E";
      magenta.intense = "base17";
    }
    // {
      name = "Gruvbox ${darkness}";
    };

  mkProfile =
    darkness:
    { fontSize }:
    {
      colorScheme = "Gruvbox_${darkness}";
      font = {
        name = "JetBrainsMono Nerd Font";
        size = fontSize;
      };
      extraConfig = {
        Appearance = {
          BoldIntense = false;
          EmojiFont = "Noto Color Emoji,${toString fontSize},-1,5,400,0,0,0,0,0,0,0,0,0,0,1";
          Font = "JetBrainsMono Nerd Font,${toString fontSize},-1,5,500,0,0,0,0,0,0,0,0,0,0,1";
          FontHinting = true;
          WordMode = true;
          WordModeAttr = false;
        };
        General = {
          Environment = lib.concatStringsSep "," (
            lib.mapAttrsToList (name: value: "${name}=${value}") {
              BACKGROUND = darkness;
              COLORTERM = "truecolor";
              FONT_SIZE = toString fontSize;
              TERM = "konsole-256color";
            }
          );
          ShowTerminalSizeHint = false;
          TerminalColumns = 90;
          TerminalMargin = 0;
          TerminalRows = 25;
        };
        "Interaction Options" = {
          AutoCopySelectedText = true;
          ColorFilterEnabled = false;
          DropUrlsAsText = false;
          MiddleClickPasteMode = 1;
          MouseWheelZoomEnabled = false;
          TrimTrailingSpacesInSelectedText = true;
          UnderlineFilesEnabled = true;
        };
        Scrolling = {
          HighlightScrolledLines = false;
          HistorySize = 10000;
          ScrollBarPosition = 2;
        };
      };
    };

in
lib.mkMerge [
  {
    programs.konsole = {

      defaultProfile = "Dark";

      extraConfig = {
        KonsoleWindow = {
          RememberWindowSize = false;
          ShowMenuBarByDefault = false;
        };
        FileLocation = {
          scrollbackUseCacheLocation = true;
          scrollbackUseSystemLocation = false;
        };
        "Shortcut Schemes"."Current Scheme" = "Custom";
        TabBar = {
          CloseTabOnMiddleMouseButton = true;
          ExpandTabWidth = true;
          NewTabBehavior = "PutNewTabAfterCurrentTab";
        };
        ThumbnailsSettings.ThumbnailAlt = true;
      };

      colorSchemes = {
        Gruvbox_dark = mkColorScheme "dark";
        Gruvbox_light = mkColorScheme "light";
      };

      shortcutSchemes.Custom = {
        close-session = "Ctrl+Shift+W";
        close-window = "Ctrl+Shift+Q";
        new-window = "Ctrl+Shift+N";
        new-tab = "Ctrl+Shift+T";
        clone-tab = "Ctrl+Shift+R";
        detach-tab = "Ctrl+Shift+D";
        next-tab = "Ctrl+Tab";
        previous-tab = "Ctrl+Shift+Tab";
        move-tab-to-right = "Ctrl+Shift+Right";
        move-tab-to-left = "Ctrl+Shift+Left";
        split-view-left-right = "Ctrl+(";
        split-view-top-bottom = "Ctrl+)";
        split-view-auto = "Ctrl+*";
        focus-view-above = "Ctrl+Shift+K";
        focus-view-below = "Ctrl+Shift+J";
        focus-view-left = "Ctrl+Shift+H";
        focus-view-right = "Ctrl+Shift+L";
        expand-active-view = "Ctrl+Shift+]";
        shrink-active-view = "Ctrl+Shift+[";
        toggle-maximize-current-view = "Ctrl+Shift+E";
        detach-view = "Alt+Shift+D";
        edit_copy = "Ctrl+Shift+C";
        edit_paste = [
          "Ctrl+Shift+V"
          "Shift+Ins"
        ];
        paste-selection = "Ctrl+Shift+Ins";
        file_save_as = "Ctrl+Shift+S";
        file_print = "Ctrl+Shift+P";
        edit_find = "Ctrl+Shift+F";
        edit_find_next = "F3";
        edit_find_prev = "Shift+F3";
        monitor-activity = "Ctrl+Shift+A";
        monitor-silence = "Ctrl+Shift+I";
        enlarge-font = [
          "Ctrl++"
          "Ctrl+="
        ];
        shrink-font = "Ctrl+-";
        reset-font-size = "Ctrl+0";
        open_kcommand_bar = "Ctrl+Alt+I";
        options_show_menubar = "Ctrl+Shift+M";
        options_configure = "Ctrl+Shift+,";
        options_configure_keybinding = "Ctrl+>";
      };

      profiles = {
        Dark-10pt = mkProfile "dark" { fontSize = 10; };
        Dark = mkProfile "dark" { fontSize = 11; };
        Light-10pt = mkProfile "light" { fontSize = 10; };
        Light = mkProfile "light" { fontSize = 11; };
      };

    };
  }

  (lib.mkIf config.programs.konsole.enable {
    home.packages = [ smartly-sized-konsole ];

    programs.plasma.hotkeys.commands = {
      smartly-sized-konsole-dark = {
        name = "Smartly sized Konsole (dark)";
        command = "smartly-sized-konsole Dark";
        key = "Meta+Return";
      };
      smartly-sized-konsole-light = {
        name = "Smartly sized Konsole (light)";
        command = "smartly-sized-konsole Light";
        key = "Meta+Ctrl+Return";
      };
    };
  })

]
