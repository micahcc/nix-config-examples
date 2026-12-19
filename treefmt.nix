{ ... }:
{
  projectRootFile = "flake.nix";

  programs.nixfmt.enable = true;
  settings.formatter.nixfmt.options = [
    "--width"
    "90"
  ];

  programs.prettier.enable = true;
  settings.formatter.prettier = {
    includes = [ "*.md" ];
    options = [
      "--print-width"
      "90"
      "--prose-wrap"
      "always"
    ];
  };
}
