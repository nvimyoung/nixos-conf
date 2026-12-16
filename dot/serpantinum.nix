{
  config,
  lib,
  pkgs,
  serpantinum,
  ...
}:
let
  # Recreate the module's merged settings so they can be re-installed on every
  # activation. Upstream only writes settings.json when it does not exist, so
  # Nix changes never reach an existing installation.
  templateSettings = builtins.fromJSON (
    builtins.readFile "${serpantinum}/config/serpantinum/settings.json"
  );
  userSettings = lib.filterAttrsRecursive (_: v: v != null) config.programs.serpantinum.settings;
  mergedSettings = lib.recursiveUpdate templateSettings userSettings;
  settingsFile = (pkgs.formats.json { }).generate "serpantinum-settings.json" mergedSettings;
  settingsTarget = "${config.xdg.configHome}/serpantinum/settings.json";
in
{
  # Desktop shell: wallpaper, bar, launcher, notifications and theming.
  programs.serpantinum = {
    enable = true;
    systemd.enable = true;

    settings = {
      # Wallpapers are chosen from ~/wall.
      wallpaperDir = "${config.home.homeDirectory}/wall";

      # Russian UI, metric weather, refresh every 30 minutes.
      general = {
        language = "ru";
        weatherUnit = "metric";
        weatherInterval = 30;
        quickactions = false;
      };

      # Must match output "eDP-1" { scale ... } in dot/niri.nix.
      display.monitors."eDP-1".scale = 1.2;

      # Idle timers in seconds: dim at 10 min, lock at 15 min, display off at
      # 20 min, suspend at 30 min.
      idle = {
        enabled = true;
        actions = {
          dim.timeout = 600;
          lock.timeout = 900;
          dpms.timeout = 1200;
          suspend.timeout = 1800;
        };
      };

      # Top bar layout.
      bar = {
        position = "top";
        style = "solid";
        width = 58;
        height = 38;
        opacity = 100;
        autohide = false;
        autohideTimeout = 1000;
        # Five workspace indicators; niri still has Mod+1..Mod+9 binds.
        workspaceCount = 5;
        distinctPills = false;
        centerByEdges = true;
        mediaInfoMode = "duration";
        groupColors = {
          g_kb = "#c9bfff";
        };
        time.format = "HH:mm:ss";
        modules = {
          left = [
            "workspaces"
            "media"
          ];
          center = [
            "time"
            "sysmon"
          ];
          right = [
            "tray"
            [
              "kb"
              "wifi"
              "bt"
              "vol"
            ]
          ];
        };
      };

      # Application launcher at the bottom of the screen.
      launcher.position = "bottom";

      # No floating dock; the top bar is enough.
      dock.enabled = false;

      # Font, corner radius and matugen color generation.
      theme = {
        fontFamily = "Adwaita Mono";
        borderRadius = 12;
        matugen = true;
        schemeType = "scheme-smart";
      };

      # Notifications in the top-right corner with sound.
      notifications = {
        dnd = false;
        position = "top right";
        sound = true;
      };
    };
  };

  # Overwrite the live settings on every rebuild so the Nix configuration is
  # the source of truth. The file stays a regular file, so the UI can still
  # write to it between rebuilds; those edits are intentionally discarded.
  home.activation.serpantinumSettingsForce = lib.hm.dag.entryAfter [ "serpantinumSettings" ] ''
    run install -m 0644 ${settingsFile} ${lib.escapeShellArg settingsTarget}
  '';
}
