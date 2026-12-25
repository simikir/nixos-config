{ config, pkgs, ...}:

let
  symlinkDotfile = dotfile: {
    source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/home/dotfiles/${dotfile}";
  };
in {
  xdg.configFile = {
    "emacs" = symlinkDotfile "emacs";
    "hypr" = symlinkDotfile "hypr";
    "neofetch" = symlinkDotfile "neofetch";
    "noctalia" = symlinkDotfile "noctalia";
    "opencode/skills/simikir" = symlinkDotfile "llm-skills";
    "simikir" = symlinkDotfile "simikir";
  };

}
