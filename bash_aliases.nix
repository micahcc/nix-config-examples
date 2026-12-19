{ config, pkgs, ... }:
{
  programs.bash = {
    shellInit = ''
      # rebuild_switch() {
      #   sudo install-configuration "$1" switch
      # }
      # rebuild_dry_activate()
      #   sudo install-configuration "$1" dry-activate
      # }
      # rebuild_boot()
      #   sudo install-configuration "$1" boot
      # }

      # `jfu unit [journalctl-options...]`: retain journalctl's normal
      # argument handling while completing both running and installed units.
      _jfu_complete() {
        local cur
        cur="''${COMP_WORDS[COMP_CWORD]}"
        if [[ "$cur" == -* ]]; then
          COMPREPLY=( $(compgen -W '--all --boot --catalog --cursor --dmesg --follow --grep --lines --no-pager --output --priority --quiet --reverse --since --until --user -f -u' -- "$cur") )
        else
          COMPREPLY=( $(compgen -W "$(systemctl list-units --all --no-legend --no-pager 2>/dev/null | awk '{print $1}') $(systemctl list-unit-files --all --no-legend --no-pager 2>/dev/null | awk '{print $1}')" -- "$cur") )
        fi
      }
      complete -o bashdefault -o default -F _jfu_complete jfu
    '';

    shellAliases = {
      # Start with the most recent ten entries, then follow new ones.
      jfu = "journalctl -n 10 -f -u";
    };

  };
}
