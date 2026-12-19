# Sanitized NixOS Raspberry Pi examples

This repository includes a generic x86_64 laptop/desktop configuration and Raspberry Pi 4
and Pi 5 SD-card image configurations. The Pi examples use the hardware modules from
[`nixos-hardware`](https://github.com/NixOS/nixos-hardware).

## Customize your user

Put your user configuration in **`users.nix`**. That is where you should change the
username, groups, SSH public keys, and password setup for your own system. The included
`mynixos` account has no password configured by default. Set one locally before login, or
place a `hashedPassword` setting in a private, untracked module. Never commit a real
password or password hash.

## Build an image

```sh
nix build .#nixosConfigurations.x86_64-desktop.config.system.build.toplevel
nix build .#nixosConfigurations.raspberry-pi-4.config.system.build.sdImage
nix build .#nixosConfigurations.raspberry-pi-5.config.system.build.sdImage
```

The generic PC configuration is `x86_64-desktop` in `flake.nix`. Replace its placeholder
filesystem devices with your machine's actual layout. The Pi hardware-specific examples
are in `examples/raspberry-pi-4.nix` and `examples/raspberry-pi-5.nix`. Review and adapt
storage, boot, networking, and hardware settings for your board and the NixOS release you
use. These are starting-point examples, not ready-to-flash images for a particular device.

## Flash a Raspberry Pi SD card

After building the image, `result` points to the output directory. Check its contents to
identify the image file and format:

```sh
find -L result -maxdepth 2 -type f -printf '%p (%s bytes)\\n'
```

Insert the SD card and identify its **whole-device** path (for example, `/dev/sdX`, not
`/dev/sdX1`). Double-check the device: the following commands erase its contents. For a
compressed `.img.zst` image:

```sh
zstdcat result/sd-image/*.img.zst | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

If the output is an uncompressed `.img` instead, use:

```sh
sudo dd if=result/sd-image/*.img of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

Replace `/dev/sdX` with the correct whole-card device. Safely eject the card, insert it
into the Pi, then power on. Consult your board documentation for any firmware or EEPROM
prerequisites. Set up first-boot access before flashing; keep Wi-Fi credentials and other
secrets out of this repository.
