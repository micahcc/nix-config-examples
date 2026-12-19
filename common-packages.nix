{ pkgs, ... }:
{
  # Basic tools used by every active host; specialized packages stay local.
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  environment.systemPackages = with pkgs; [
    vim

    usbutils

    tmux

    shfmt
    nixfmt

    git
    git-lfs

    wget
    curl

    htop
  ];
}
