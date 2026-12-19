#!/usr/bin/env bash
set -eu

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: Please run as root"
    exit 1
fi

usage() {
    echo "Usage: $0 [--force] <system-closure-path> <boot|switch|test|...>"
    exit 1
}

force=
args=()

while [[ $# -gt 0 ]]; do
    case $1 in
    -h | --help)
        usage
        ;;
    -f | --force)
        force=true
        shift
        ;;
    *)
        args+=("$1")
        shift
        ;;
    esac
done

if [[ "${#args[@]}" -ne 2 ]]; then
    usage
fi

function onError() {
    echo "ERROR: error raised, the state of the system is NOT fully switched to new configuration."
    echo "please review /run/ and /nix/var/nix/profiles/"
    exit 1
}
trap 'onError' ERR

system_store_path_unresolved=${args[0]}
operation=${args[1]}

# Check that store path target looks like a valid nixos configuration we could switch to.
if [[ ! -e "${system_store_path_unresolved}/bin/switch-to-configuration" ]]; then
    echo "ERROR: Provided path is not a valid nixos configuration: ${system_store_path_unresolved}"
    echo "Refusing to switch"
    exit 1
fi

system_store_path=$(readlink -e "${system_store_path_unresolved}")
unset system_store_path_unresolved

booted="$(readlink -e /run/booted-system/{initrd,kernel,kernel-modules})"
booted_params="$(cat /run/booted-system/kernel-params)"
built="$(readlink -e "${system_store_path}"/{initrd,kernel,kernel-modules})"
built_params="$(cat "${system_store_path}"/kernel-params)"
if [[ ("$booted" != "$built" || "$booted_params" != "$built_params") && "${operation}" != "boot" ]]; then
    echo
    echo "WARNING: The new system uses a different kernel, kernel modules, or initrd"
    echo "than those used by the currently running system."
    echo "The correct way to switch to the new system is to run:"
    echo " $ install-configuration ${system_store_path} boot"
    echo " $ sudo reboot"
    echo "This will add the new system to the bootloader and reboot into the new system."

    if [[ -z "$force" ]]; then
        echo "For safety, this script will not do anything. If you know what you're doing, you"
        echo "can still switch without rebooting using the --force option."
        echo
        exit
    else
        echo "Since --force is enabled, we are proceeding anyway..."
    fi
fi

if [[ "${operation}" != "test" ]]; then
    nix-env -p /nix/var/nix/profiles/system --set "${system_store_path}"
fi

"${system_store_path}"/bin/switch-to-configuration "${operation}"
echo "OK: $(readlink -e /run/current-system)"
echo "next boot: $(readlink -f /nix/var/nix/profiles/system)"
