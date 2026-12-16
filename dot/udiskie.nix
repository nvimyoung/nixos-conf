{ ... }:
{
  # Automatic removable drive mounting (needs services.udisks2 on NixOS).
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };
}
