{ lib, ... }:
{
  # Pi 4-specific settings. The hardware module is provided by nixos-hardware.
  hardware.raspberry-pi.firmware.enable = true;

  # The upstream SD-image module may enable filesystems unsupported by the
  # selected Pi kernel; keep the example focused on ext4 SD-card images.
  boot.supportedFilesystems.zfs = lib.mkForce false;
}
