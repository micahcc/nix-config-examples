{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Set your time zone.
  time.timeZone = "US/Pacific";
  services.chrony = {
    enable = true;
    initstepslew.enabled = true;
    extraConfig = ''
      maxclockerror 10
      maxslewrate 100000
      makestep 1 -1
    '';
    servers = [
      "time.cloudflare.com"
      "time.google.com"
      "time1.google.com"
      "0.pool.ntp.org"
      #"ntp.ubuntu.com"
      #"0.arch.pool.ntp.org"
      #"1.arch.pool.ntp.org"
      #"2.arch.pool.ntp.org"
      #"3.arch.pool.ntp.org"
    ];
  };
}
