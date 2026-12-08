{ pkgs, ... }:

{
  imports = [ ./yazi.nix ];

  # packages common to linux and darwin

  home.packages = with pkgs; [
    # langs
    cargo
    gcc
    ghc
    python313
    python313Packages.pip
    # go
    go
    mage
    #nodejs_23
    protobuf
    protoc-gen-go
    grpcui

    # devel
    gnumake42
    httpie
    k3d
    kind
    krew
    ruff

    # cli
    ack
    #azure-cli
    bat
    claude-code
    devbox
    devenv
    ffmpeg
    fzf
    fishPlugins.grc
    gh
    gifsicle
    grc
    imagemagick
    inkscape
    just
    jq
    mmv-go
    nil
    nixfmt
    nixVersions.nix_2_34
    pandoc
    rar
    rename
    rdfind
    # kitty
    tldr
    ty
    wmctrl    # video-downloader
    yq
    yt-dlp

    # task warrior
    taskwarrior3
    taskwarrior-tui
    python313Packages.bugwarrior
    #syncall
    vit

    # apps
    brave
    comical
    firefox
    gpxsee
    helix
    # jetbrains.idea-community
    #jetbrains.goland
    jetbrains.pycharm
    mpv
    #steam

    # libs
    libwebp
    zlib

    # lsp
    docker-language-server
    docker-compose-language-service
    fish-lsp
    just-lsp
    jq-lsp
    python313Packages.jedi-language-server
    python313Packages.python-lsp-server
    taplo
    temurin-jre-bin-21
    tombi
    superhtml
    vscode-langservers-extracted
    yaml-language-server
  ];
}
