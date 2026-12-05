# Portable hardware configuration.
# Disks are mounted by filesystem label, not by UUID, so replacing a disk or
# installing on another machine does not require editing this file.
# Expected labels: nixos (/), boot (ESP), swap, hdd (optional data disk).
#
# Do not run `nixos-generate-config` on this file: it would overwrite the
# labels with machine-specific UUIDs.
#
# On a new machine label the partitions once (check devices with `lsblk -f`):
#   sudo e2label /dev/sdXN nixos
#   sudo fatlabel /dev/sdXN boot
#   sudo swaplabel -L swap /dev/sdXN
#   sudo e2label /dev/sdXN hdd
{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # Broad storage/USB/VM driver set: the same initrd can find root on SATA,
  # NVMe, USB, eMMC and virtio disks.
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usbhid"
    "usb_storage"
    "uas"
    "sd_mod"
    "mmc_block"
    "sdhci"
    "sdhci_pci"
    "sdhci_acpi"
    "vmd"
    "virtio_pci"
    "virtio_blk"
    "virtio_scsi"
  ];
  boot.initrd.kernelModules = [ ];
  # KVM is not required for boot. Load both vendor modules; NixOS ignores
  # the one that does not match the CPU (SuccessExitStatus = "0 1").
  boot.kernelModules = [
    "kvm-intel"
    "kvm-amd"
  ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  # Optional data disk. nofail lets the machine boot even if it is missing.
  fileSystems."/hdd" = {
    device = "/dev/disk/by-label/hdd";
    fsType = "ext4";
    options = [
      "nofail"
      "x-systemd.device-timeout=10s"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-label/swap"; }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  # Include microcode for both vendors; the kernel loads the matching one.
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
