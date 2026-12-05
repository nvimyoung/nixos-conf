{ ... }:
{
  # Per-project development environments from .envrc files.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
