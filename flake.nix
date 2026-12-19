{
  description = "Sanitized NixOS Raspberry Pi 4 and Pi 5 examples";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nixos-hardware, ... }:
    let
      common = [
        ./users.nix
        ./common-packages.nix
        ./common-nix.nix
        ./locale.nix
        ./time.nix
      ];
      mkPi =
        name: system: hardwareModule: extraModules:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules =
            common
            ++ [
              hardwareModule
              (nixpkgs + "/nixos/modules/installer/sd-card/sd-image-aarch64.nix")
              ({ ... }: {
                networking.hostName = name;
                system.stateVersion = "24.11";
                services.openssh.enable = true;
                boot.supportedFilesystems.zfs = nixpkgs.lib.mkForce false;
              })
            ]
            ++ extraModules;
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-rfc-style;
      formatter.aarch64-linux = nixpkgs.legacyPackages.aarch64-linux.nixfmt-rfc-style;

      nixosConfigurations = {
        x86_64-desktop = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = common ++ [
            ({ ... }: {
              networking.hostName = "example-desktop";
              networking.networkmanager.enable = true;
              system.stateVersion = "24.11";
              boot.loader.systemd-boot.enable = true;
              boot.loader.efi.canTouchEfiVariables = true;
              services.openssh.enable = true;
              # Replace with the filesystems and boot devices for your machine.
              fileSystems."/" = {
                device = "/dev/disk/by-label/NIXOS";
                fsType = "ext4";
              };
              fileSystems."/boot" = {
                device = "/dev/disk/by-label/BOOT";
                fsType = "vfat";
              };
            })
          ];
        };
        raspberry-pi-4 = mkPi "raspberry-pi-4" "aarch64-linux" nixos-hardware.nixosModules.raspberry-pi-4 [
          ./examples/raspberry-pi-4.nix
        ];
        raspberry-pi-5 = mkPi "raspberry-pi-5" "aarch64-linux" nixos-hardware.nixosModules.raspberry-pi-5 [
          ./examples/raspberry-pi-5.nix
        ];
      };
    };
}
