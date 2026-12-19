#!/usr/bin/env bash
set -eu

cat <<'EOF'
nftables cheatsheet
===================

On a NixOS box the ruleset is DECLARATIVE. Anything you add with `nft add`
is gone on the next `nixos-rebuild switch` or reboot. Use the runtime
commands below to inspect and to try a rule out; put the keeper in the
NixOS config (see NIXOS OPTIONS at the bottom).

INSPECT
-------
  nft list ruleset                  # everything, as loaded
  nft -a list ruleset               # same, with rule handles (needed to delete)
  nft list tables                   # which tables exist
  nft list table inet nixos-fw      # the NixOS firewall table
  nft list table ip nixos-nat       # the NixOS nat table (v4)
  nft list chain inet nixos-fw forward
  nft list chain inet nixos-fw input-allow

  Counters (which rules are actually matching):
  nft list ruleset -a | grep -A2 counter
  nft reset counters                # zero them, then re-check

  Watch packets hit rules (add `log` to a rule first, or):
  journalctl -kf | grep -i nft

WHAT IS A FORWARD / WHAT IS OPEN
--------------------------------
  Open inbound ports    -> chain input-allow in table inet nixos-fw
  Routed traffic policy -> chain forward ("policy drop" = filtered)
  Allowed routing       -> chain forward-allow
  Port forwards (DNAT)  -> chain pre in table ip nixos-nat
  Masquerade / SNAT     -> chain post in table ip nixos-nat

  nft list chain ip nixos-nat pre    # see DNAT port forwards
  nft list chain ip nixos-nat post   # see masquerade

  conntrack -L                       # live connections being tracked
  conntrack -L -d 192.0.2.10         # ...to one host

ADD (runtime, ephemeral)
------------------------
  Open a TCP port inbound:
  nft add rule inet nixos-fw input-allow tcp dport 8080 accept

  Open a UDP port inbound:
  nft add rule inet nixos-fw input-allow udp dport 51820 accept

  Open a port range / set:
  nft add rule inet nixos-fw input-allow tcp dport { 80, 443, 8000-8010 } accept

  Open a port only from the LAN:
  nft add rule inet nixos-fw input-allow iifname "intern0" tcp dport 8080 accept
  nft add rule inet nixos-fw input-allow ip saddr 192.0.2.10/24 tcp dport 8080 accept

  Allow routing between two interfaces:
  nft add rule inet nixos-fw forward-allow iifname "wg0" oifname "intern0" accept

  Port forward from the internet to a LAN host (needs BOTH rules):
  nft add rule ip nixos-nat pre iifname "extern0" tcp dport 25565 dnat to 192.0.2.10:25565
  # the forward side is already handled by: ct status dnat accept

  Insert at the TOP of a chain instead of the bottom:
  nft insert rule inet nixos-fw input-allow tcp dport 8080 accept

  Dry-run a whole file without loading it:
  nft -c -f /etc/nftables.rules

REMOVE
------
  Deleting needs the rule HANDLE, so list with -a first:
  nft -a list chain inet nixos-fw input-allow
      ... tcp dport 8080 accept # handle 42
  nft delete rule inet nixos-fw input-allow handle 42

  Flush one chain (empties it, keeps the chain):
  nft flush chain inet nixos-fw input-allow

  Nuke everything (you will lose the router's firewall until reload):
  nft flush ruleset

  Put the NixOS ruleset back after fiddling:
  systemctl restart nftables
  # or, to reload firewall + nat together:
  nixos-rebuild switch

TEMPORARY OPEN (NixOS helper, survives nothing but is clean)
------------------------------------------------------------
  The nixos-fw table has a `temp-ports` set wired into input-allow:
  nft add element inet nixos-fw temp-ports { tcp . 8080 }
  nft delete element inet nixos-fw temp-ports { tcp . 8080 }
  nft list set inet nixos-fw temp-ports

DEBUGGING "WHY IS THIS BLOCKED"
-------------------------------
  1. Is it inbound to this host, or routed through it?
       inbound -> input / input-allow
       routed  -> forward / forward-allow
  2. nft list chain inet nixos-fw input    # check "policy drop"
  3. Add a log rule just before the drop:
       nft add rule inet nixos-fw input-allow log prefix "fw-miss: " level info
       journalctl -kf | grep fw-miss
  4. Reverse-path filter drops look like nothing at all. Check:
       nft list chain inet nixos-fw rpfilter
  5. Is forwarding even on?
       sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding

IPTABLES -> NFT TRANSLATION
---------------------------
  iptables-translate -A INPUT -p tcp --dport 22 -j ACCEPT
  ip6tables-translate ...
  iptables -L -v            # still works, reads the nft tables via nft backend
  nft list ruleset          # ...but this is the real view

NIXOS OPTIONS (where to make it stick)
--------------------------------------
  networking.nftables.enable            = true;
  networking.firewall.filterForward     = true;   # forward chain policy drop
  networking.firewall.allowedTCPPorts   = [ 80 443 ];
  networking.firewall.allowedUDPPorts   = [ 51820 ];
  networking.firewall.trustedInterfaces = [ "intern0" "wg0" ];
  networking.firewall.extraInputRules   = ''...'';  # -> chain input-allow
  networking.firewall.extraForwardRules = ''...'';  # -> chain forward-allow
  networking.nat.forwardPorts           = [ { ... } ];  # -> DNAT
  networking.nftables.tables.<name>     = { ... };      # whole extra table

  Rules use nft syntax, not iptables. Note pingLimit differs between
  backends: "2/second burst 5 packets", not "--limit 2/second".
EOF
