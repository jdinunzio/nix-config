{
  lib,
  osConfig ? { },
  pkgs,
  ...
}:

let
  enableZipGeeqie = pkgs.stdenv.hostPlatform.isLinux && (osConfig.programs.fuse.enable or false);
  zipGeeqie = pkgs.writeShellApplication {
    name = "zip-geeqie";
    runtimeInputs = with pkgs; [
      coreutils
      geeqie
      mount-zip
    ];
    text = builtins.readFile ./dotfiles/scripts/zip-geeqie;
  };
in
{
  home.file = lib.mkIf enableZipGeeqie {
    ".local/bin/zip-geeqie" = {
      source = lib.getExe zipGeeqie;
      executable = true;
    };
  };

  programs.yazi = {
    enable = true;
    shellWrapperName = "yy";
    enableBashIntegration = false;
    enableFishIntegration = false;
    enableNushellIntegration = false;
    enableZshIntegration = false;

    settings = {
      opener.typora = [
        {
          run = if pkgs.stdenv.hostPlatform.isDarwin then "/usr/bin/open -a Typora %s" else "typora %s";
          orphan = true;
          desc = "Typora";
        }
      ];
      open.prepend_rules = [
        {
          url = "*.md";
          use = "typora";
        }
        {
          url = "*.markdown";
          use = "typora";
        }
      ];
    };

    keymap.mgr.prepend_keymap = lib.mkIf enableZipGeeqie [
      {
        on = [
          "g"
          "z"
        ];
        run = ''shell --block -- "$HOME/.local/bin/zip-geeqie" %h'';
        desc = "Mount ZIP and view in Geeqie";
      }
    ];
  };
}
