{ pkgs, ... }:
{
  # User packages that are not tied to a specific module.
  home.packages = with pkgs; [
    # Audio and brightness.
    brightnessctl
    pavucontrol
    playerctl
    # pactl is required by `serpantinum screenshot` (Mod+P) for its
    # dependency check and for recording audio; PipeWire provides the
    # actual sound server.
    pulseaudio

    # Files, disks and archives.
    _7zz # 7-Zip (7z/7zz), not the old p7zip
    fd
    gparted
    ncdu
    tree
    unar

    # System information and hardware monitoring.
    fastfetch # shown by the `ff` alias
    hardinfo2
    lshw
    mission-center
    pciutils
    smartmontools
    usbutils

    # Media, images.
    ffmpeg
    loupe
    vlc # default handlers live in dot/mime.nix

    # Backups and sync.
    borgbackup
    rclone
    restic
    rsync

    # Android and removable media.
    android-tools
    libmtp

    # Wayland clipboard CLI (wl-copy/wl-paste).
    wl-clipboard

    # Audio visualizer, office suite and scripting.
    cava
    libreoffice
    python3

    # Messengers and Windows compatibility.
    telegram-desktop
    vesktop
    wine

    # NixOS rebuild helper.
    nh
  ];
}
