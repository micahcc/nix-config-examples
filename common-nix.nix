{
  config,
  lib,
  pkgs,
  ...
}:
{
  nixpkgs.overlays = [ (import ./pkgs/overlay.nix) ];

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "mynixos"
      ];
    };
  };
}
