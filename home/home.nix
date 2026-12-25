{ config, pkgs, ...}:

{
  imports = [
    ./shell.nix
    ./terminal.nix
    ./llm.nix
    ./browser.nix
    ./dotfiles/default.nix
  ];

  home.packages = with pkgs; [
    sshfs

    grim
    pavucontrol
    networkmanagerapplet

    (python3.withPackages (pythonpackages: with pythonpackages; [
      notebook
      numpy
      pandas
      matplotlib
      sympy

      pypdf
      pdfplumber
    ]))

    just
    paraview
    pdftk

    digikam
    gimp
    inkscape
    libreoffice
    scribus
    spotify

    fira-code
    fira-code-symbols
    nerd-fonts.fira-code
    corefonts
    carlito
  ];

  fonts.fontconfig.enable = true;

  programs = {
    htop.enable = true;
    rclone.enable = true;

    git = {
      enable = true;
      settings.user = {
        name = "simikir";
        email = "simi@kir.org";
      };
    };

    nh = {
      enable = true;
      osFlake = "~/nixos-config/flake.nix";
    };

    hyprlock.enable = true;
    noctalia.enable = true;

    satty.enable = true;

    texlive = {
      enable = true;
      packageSet = pkgs.texliveFull;
    };

    emacs = {
      enable = true;
      package = pkgs.emacs-gtk;
    };

    pandoc.enable = true;

    thunderbird.enable = true;
  };

  home.sessionVariables = {
    WINIT_X11_SCALE_FACTOR = 1;
    EDITOR = "emacsclient -tq";
    VISUAL = "emacsclient -cq";
  };

  # this value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update home Manager without changing this value. See
  # the home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "26.11";

}
