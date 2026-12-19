{
  lib,
  chromium,
  makeDesktopItem,
  symlinkJoin,
  writeShellScriptBin,
}:
let
  launcher = writeShellScriptBin "notion-web" ''
    exec ${lib.getExe chromium} --app=https://www.notion.so/login "$@"
  '';
  desktopItem = makeDesktopItem {
    name = "notion-web";
    desktopName = "Notion";
    comment = "Notion web app in Chromium";
    exec = "${launcher}/bin/notion-web";
    icon = "chromium";
    categories = [ "Office" ];
    terminal = false;
  };
in
symlinkJoin {
  name = "notion-web";
  paths = [
    launcher
    desktopItem
  ];
  meta = {
    description = "Notion web app launcher using Chromium";
    homepage = "https://www.notion.so/";
    mainProgram = "notion-web";
    platforms = lib.platforms.linux;
  };
}
