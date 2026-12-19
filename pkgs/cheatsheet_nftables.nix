{ writeShellScriptBin }:
writeShellScriptBin "cheatsheet_nftables" (builtins.readFile ./cheatsheet_nftables.sh)
