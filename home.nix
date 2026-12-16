# Per-user configuration (Home Manager) for "vimyoung".
{
  config,
  pkgs,
  serpantinum,
  ...
}:
{
  # Desktop environment: the session is unusable without these.
  imports = [
    serpantinum.homeManagerModules.default

    ./dot/kitty.nix
    ./dot/niri.nix
    ./dot/serpantinum.nix

    # User applications, tools and shell configuration.
    ./dot/bash.nix
    ./dot/btop.nix
    ./dot/cliphist.nix
    ./dot/direnv.nix
    ./dot/firefox.nix
    ./dot/git.nix
    ./dot/mime.nix
    ./dot/neovim.nix
    ./dot/opencode.nix
    ./dot/packages.nix
    ./dot/spotdl.nix
    ./dot/udiskie.nix
    ./dot/yazi.nix
  ];

  # Basic account settings; never change stateVersion after the first install.
  home = {
    username = "vimyoung";
    homeDirectory = "/home/vimyoung";
    stateVersion = "26.05";
  };

  # Create the standard XDG folders (Downloads, Documents, ...).
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  # niri compositor config, generated from Nix settings in dot/niri.nix.

  # Default programs and Wayland flags for GUI toolkits.
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  # Use the GTK3 theme for Qt applications.
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  # Bibata mouse cursor for Wayland and X11 applications.
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 22;

    gtk.enable = true;
    x11.enable = true;
  };
}
