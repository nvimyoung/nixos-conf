# Spotify downloader (spotdl).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Settings live in the flake so the config is reproducible. spotdl only
  # writes this file when asked to with --generate-config, so a read-only
  # symlink into the store is fine; edit it here and rebuild instead.
  #
  # The client id/secret and the Genius token below are spotdl's bundled
  # public defaults (see spotdl/utils/config.py), not personal credentials.
  settings = {
    client_id = "5f573c9620494bae87890c0f08a60293";
    client_secret = "212476d9b0f3472eaa762d90b19b0ba8";
    auth_token = null;
    user_auth = false;
    headless = false;
    cache_path = "${config.home.homeDirectory}/.config/spotdl/.spotipy";
    no_cache = false;
    max_retries = 3;
    use_cache_file = false;
    use_official_api = false;
    # Tried in order; later entries are fallbacks if an earlier one fails.
    audio_providers = [
      "youtube-music"
      "youtube"
      "soundcloud"
      "bandcamp"
      "piped"
    ];
    lyrics_providers = [
      "genius"
      "azlyrics"
      "musixmatch"
    ];
    genius_token = "alXXDbPZtK1m2RrZ8I4k2Hn8Ahsd0Gh_o076HYvcdlBvmc0ULL1H8Z8xRlew5qaG";
    playlist_numbering = false;
    playlist_retain_track_cover = false;
    scan_for_songs = false;
    m3u = null;
    # spotdl does not expand "~", so use the resolved home directory.
    output = "${config.home.homeDirectory}/Music/spotdl/{artist} - {title}.{output-ext}";
    overwrite = "skip";
    search_query = null;
    ffmpeg = "ffmpeg";
    bitrate = "320k";
    ffmpeg_args = null;
    format = "mp3";
    save_file = null;
    filter_results = true;
    album_type = null;
    threads = 8;
    cookie_file = null;
    restrict = null;
    print_errors = false;
    sponsor_block = false;
    preload = false;
    archive = "${config.home.homeDirectory}/.local/share/spotdl/archive.txt";
    load_config = true;
    log_level = "INFO";
    simple_tui = false;
    fetch_albums = false;
    id3_separator = "/";
    ytm_data = false;
    add_unavailable = false;
    generate_lrc = false;
    force_update_metadata = false;
    only_verified_results = false;
    sync_without_deleting = false;
    max_filename_length = null;
    yt_dlp_args = null;
    detect_formats = null;
    save_errors = null;
    ignore_albums = null;
    proxy = null;
    skip_explicit = false;
    log_format = null;
    redownload = false;
    skip_album_art = false;
    create_skip_file = false;
    respect_skip_file = false;
    sync_remove_lrc = false;
    web_use_output_dir = false;
    port = 8800;
    host = "localhost";
    keep_alive = false;
    enable_tls = false;
    key_file = null;
    cert_file = null;
    ca_file = null;
    allowed_origins = null;
    keep_sessions = false;
  };
in
{
  # The spotdl CLI itself.
  home.packages = [ pkgs.spotdl ];

  xdg.configFile."spotdl/config.json" = {
    text = builtins.toJSON settings;
    # The old file was written by spotdl; replace it with the managed one.
    force = true;
  };

  # Music library for downloads and the archive of already-fetched tracks.
  home.activation.createSpotdlDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    		run mkdir -p "$HOME/Music/spotdl" "$HOME/.local/share/spotdl"
    	'';
}
