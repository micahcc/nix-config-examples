{ writeShellScriptBin }:
writeShellScriptBin "install-configuration" (builtins.readFile ./install-configuration.sh)
