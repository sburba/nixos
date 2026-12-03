{ config, pkgs, nixpkgs-unstable, antigravity-nix, ... }:

let
  unstable = import nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in
{
  home.username = "sburba";
  home.homeDirectory = "/home/sburba";

  # Packages that should be installed to the user profile.
  home.packages = with pkgs; [
    # archives
    zip
    unzip

    # utils
    jq # A lightweight and flexible command-line JSON processor
    wl-clipboard # cli copy/past

    # nix related
    #
    # it provides the command `nom` works just like `nix`
    # with more details log output
    nix-output-monitor
    nixfmt

    # Monitoring
    btop  # replacement of htop/nmon
    iotop # io monitoring
    iftop # network monitoring
    strace # system call monitoring
    ltrace # library call monitoring
    lsof # list open files

    # system tools
    sysstat
    lm_sensors # for `sensors` command
    ethtool
    pciutils # lspci
    usbutils # lsusb
    nmap
    dig

    # Development
    gh
    unstable.devenv
    direnv
    gnome-boxes

    # GUIs
    icon-library
    signal-desktop
    google-chrome
    steam
    antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Sam Burba";
        email = "github@samburba.com";
      };
      init.defaultBranch = "main";
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    withPython3 = false;
    withRuby = false;
    extraConfig = ''
      set expandtab
      set tabstop=2
      set softtabstop=2
      set shiftwidth=2
      set ignorecase
      set smartcase
    '';
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    initContent = ''
      export PATH="$PATH:$HOME/.local/bin"
      eval "$(direnv hook zsh)"
    '';

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "vi-mode" ];
      theme = "robbyrussell";
    };

    shellAliases = {
      sudo = "sudo ";
      nixup = "sudo nixos-rebuild switch";
      nixtest = "sudo nixos-rebuild test";
      urldecode = "python3 -c 'import sys, urllib.parse as ul; print(ul.unquote_plus(sys.stdin.read()))'";
      urlencode = "python3 -c 'import sys, urllib.parse as ul; print(ul.quote_plus(sys.stdin.read()))'";
    };
  };

  programs.vscode = {
    enable = true;
    package = pkgs.vscode.fhs;
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        identityAgent = "~/.1password/agent.sock";
      };
      "server" = {
        hostname = "login.burba.io";
        port = 2224;
      };
    };
  };

  # Enable floating by default for the following apps
  home.file.".config/cosmic/com.system76.CosmicSettings.WindowRules/v1/tiling_exception_custom".text = ''
[
  (
    appid: "signal",
    title: ".*",
    enabled: true,
  ),
  (
    appid: "1password",
    title: ".*",
    enabled: true,
  )
]
  '';

  # This value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update home Manager without changing this value. See
  # the home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "25.05";
}
