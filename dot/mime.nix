# Default handlers for URL schemes and media files.
{ lib, ... }:
let
  # Formats VLC should open by default. Enumerated because mimeapps.list has
  # no wildcard support; add more here if a file still opens elsewhere.
  videoTypes = [
    "video/mp4"
    "video/x-matroska"
    "video/webm"
    "video/ogg"
    "video/x-ogm+ogg"
    "video/x-theora+ogg"
    "video/x-msvideo"
    "video/quicktime"
    "video/x-flv"
    "video/mpeg"
    "video/mp2t"
    "video/3gpp"
    "video/x-ms-wmv"
    "video/x-ms-asf"
    "video/x-m4v"
    "video/x-f4v"
    "video/vnd.rn-realvideo"
  ];
  audioTypes = [
    "audio/mpeg"
    "audio/mp4"
    "audio/x-m4a"
    "audio/aac"
    "audio/flac"
    "audio/x-flac"
    "audio/ogg"
    "audio/opus"
    "audio/vorbis"
    "audio/wav"
    "audio/x-wav"
    "audio/webm"
    "audio/x-ms-wma"
    "audio/x-aiff"
    "audio/x-ape"
    "audio/x-musepack"
    "audio/x-wavpack"
    "audio/3gpp"
    "audio/amr"
    "audio/x-amr"
    "audio/x-matroska"
  ];
  playlistTypes = [
    "audio/mpegurl"
    "audio/x-mpegurl"
    "application/vnd.apple.mpegurl"
    "application/x-mpegurl"
    "audio/x-scpls"
    "application/pls+xml"
  ];
in
{
  # Previously a hand-written ~/.config/mimeapps.list; Home Manager now owns
  # the file, so keep the existing associations here.
  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      # Messengers.
      "x-scheme-handler/discord" = "vesktop.desktop";
      "x-scheme-handler/tg" = "org.telegram.desktop.desktop";
      "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
      "x-scheme-handler/ton" = "org.telegram.desktop.desktop";
    }
    // lib.genAttrs (videoTypes ++ audioTypes ++ playlistTypes) (_: "vlc.desktop");

    associations.added = {
      "x-scheme-handler/tg" = [ "org.telegram.desktop.desktop" ];
      "x-scheme-handler/tonsite" = [ "org.telegram.desktop.desktop" ];
      "x-scheme-handler/ton" = [ "org.telegram.desktop.desktop" ];
    };
  };

  # The old file was hand-written; replace it with the managed one.
  xdg.configFile."mimeapps.list".force = true;
}
