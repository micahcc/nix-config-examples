{ ... }:
{
  users.users.mynixos = {
    isNormalUser = true;
    description = "Example NixOS user";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];

    # No password is configured by default. Set one locally before login, or
    # use a private module with: hashedPassword = "<your-yescrypt-hash>";
    # Generate a yescrypt hash with: mkpasswd -m yescrypt
  };
}
