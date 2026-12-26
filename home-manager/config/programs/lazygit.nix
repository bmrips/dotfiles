{ config, lib, ... }:

{
  home.shellAliases.lg = lib.mkIf config.programs.lazygit.enable "lazygit";

  programs.lazygit.settings = lib.mkMerge [

    {
      customCommands = [
        {
          description = "Push commit";
          context = "commits";
          key = "P";
          prompts = [
            {
              title = "Which remote shall the commit be pushed to?";
              condition = "{{if .SelectedLocalBranch.UpstreamRemote}}false{{end}}";
              type = "menuFromCommand";
              command = "git remote";
              key = "PushRemote";
            }
          ];
          command = ''
            {{- if .SelectedLocalBranch.UpstreamRemote -}}
            git push --force-with-lease {{.SelectedLocalBranch.UpstreamRemote}} {{.SelectedLocalCommit.Hash}}:{{.SelectedLocalBranch.UpstreamBranch}}
            {{- else if .PushRemote -}}
            git push {{.PushRemote}} {{.SelectedLocalCommit.Hash}}:{{.SelectedLocalBranch.Name}}
            {{- end -}}
          '';
          loadingText = "Pushing commit...";
          output = "log";
        }
      ];
      git.overrideGpg = true;
      gui = {
        nerdFontsVersion = "3";
        skipAmendWarning = true;
        skipDiscardChangeWarning = true;
        skipStashWarning = true;
        skipRewordInEditorWarning = true;
        theme.authorColors = {
          "Benedikt Rips" = "cyan";
          "Rips, Benedikt" = "cyan";
        };
      };
      promptToReturnFromSubprocess = false;
      update.method = "never";
    }

    (lib.mkIf config.programs.delta.enable {
      git.diffRenderers = [
        { command = "delta --{{colorScheme}} --paging=never --width=-1"; }
        { command = "delta --{{colorScheme}} --paging=never --width=-1 --side-by-side"; }
      ];
    })

    (lib.mkIf config.programs.gh.enable {
      customCommands = [
        {
          description = "Open Github PR in browser";
          context = "localBranches";
          key = "G";
          command = "gh pr view --web bmrips:{{.SelectedLocalBranch.Name}}";
        }
        {
          description = "Open Github PR in browser";
          context = "commits";
          key = "G";
          command = "gh pr view --web";
        }
      ];
    })

  ];
}
