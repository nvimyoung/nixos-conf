{ ... }:
{
  # Bash plus shortcuts; `switch` rebuilds this flake.
  programs.bash = {
    enable = true;
    shellAliases = {
      switch = "nh os switch . --hostname vimyoung";
      ff = "clear && fastfetch";
      nd = "nix develop";
      ns = "nix shell";
      nr = "nix run";
      clean = "nh clean all";
      gens = "nixos-rebuild list-generations";
    };
  };

  # Smarter `cd` and fuzzy command/history search.
  programs.zoxide.enable = true;
  programs.fzf.enable = true;

  # Modern replacements for `cat` and `ls`.
  programs.bat.enable = true;
  programs.eza.enable = true;

  # Git TUI.
  programs.lazygit.enable = true;
}
