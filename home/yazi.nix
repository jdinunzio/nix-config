{
  lib,
  osConfig ? { },
  pkgs,
  ...
}:

let
  enableArchiveViewer = pkgs.stdenv.hostPlatform.isLinux && (osConfig.programs.fuse.enable or false);
  archiveViewer = pkgs.writeShellApplication {
    name = "archive-viewer";
    runtimeInputs = with pkgs; [
      coreutils
      geeqie
      mount-zip
    ];
    text = builtins.readFile ./dotfiles/scripts/archive-viewer;
  };
  archiveMounter = pkgs.writeShellApplication {
    name = "archive-mounter";
    runtimeInputs = with pkgs; [
      coreutils
      util-linux
    ];
    text = builtins.readFile ./dotfiles/scripts/archive-mounter;
  };
in
{
  home.packages = with pkgs; [
    coreutils
    gnutar
    gzip
    zip
  ];

  home.file = lib.mkIf enableArchiveViewer {
    ".local/bin/archive-viewer" = {
      source = lib.getExe archiveViewer;
      executable = true;
    };
    ".local/bin/archive-mounter" = {
      source = lib.getExe archiveMounter;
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
    ++ lib.optionals enableArchiveViewer [
      {
        on = [
          "g"
          "z"
        ];
        run = ''shell --block -- archive-viewer %h'';
        desc = "Mount archive read/write and open image viewer";
      }
      {
        on = [
          "g"
          "m"
        ];
        run = ''shell --block -- mnt=$(archive-mounter %h mount) && ya emit tab_create "$mnt"'';
        desc = "Mount hovered archive read/write in a new tab";
      }
      {
        on = [
          "g"
          "u"
        ];
        run = ''shell --block -- archive-mounter %h unmount'';
        desc = "Unmount hovered archive and remove its mount folder";
      }
    ];
  };
}
