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

    ./dot/system/kitty.nix
    ./dot/system/niri.nix
    ./dot/system/serpantinum.nix

    # User applications, tools and shell configuration.
    ./dot/user/bash.nix
    ./dot/user/btop.nix
    ./dot/user/cliphist.nix
    ./dot/user/direnv.nix
    ./dot/user/firefox.nix
    ./dot/user/git.nix
    ./dot/user/mime.nix
    ./dot/user/neovim.nix
    ./dot/user/opencode.nix
    ./dot/user/packages.nix
    ./dot/user/spotdl.nix
    ./dot/user/udiskie.nix
    ./dot/user/yazi.nix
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
