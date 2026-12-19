{ lib, ... }:
{
  # Pi 5-specific device-tree overlay examples.
  hardware.raspberry-pi.configtxt.deviceTreeOverlays.pi5 = [
    { dwc2.dr_mode = "host"; }
    { pcie-32bit-dma-pi5 = { }; }
    { pciex1-compat-pi5.no-mip = true; }
  ];

  # The pinned Raspberry Pi kernel does not provide a ZFS module.
  boot.supportedFilesystems.zfs = lib.mkForce false;
  hardware.enableAllHardware = lib.mkForce false;
  hardware.raspberry-pi.firmware.uboot.enable = true;
}
