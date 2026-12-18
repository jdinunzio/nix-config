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
  home.packages = with pkgs; [
    coreutils
    gnutar
    gzip
    zip
  ];

  home.file = lib.mkIf enableZipGeeqie {
    ".local/bin/zip-geeqie" = {
      source = lib.getExe zipGeeqie;
      executable = true;
    };
  };

  programs.yazi = {
    enable = true;
    plugins.zip-folders = ./dotfiles/yazi/plugins/zip-folders.yazi;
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

    keymap.mgr.prepend_keymap = [
      {
        on = [
          "c"
          "z"
        ];
        run = "plugin zip-folders";
        desc = "ZIP each selected or hovered folder";
      }
      {
        on = [
          "c"
          "t"
        ];
        run = "plugin zip-folders tar.gz";
        desc = "tar.gz each selected or hovered folder";
      }
    ]
    ++ lib.optionals enableZipGeeqie [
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
