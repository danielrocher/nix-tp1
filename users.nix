{ config, pkgs, ... }:
{
  # Utilisateur admin avec accès SSH par clé
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG+J/W2BVkRcM1XyOUqwOMIjYPUAor+S4QdVkTbq5iGR admin@ci"
    ];
    # mot de passe 'azerty' pour test (à changer)
    hashedPassword = "$6$xXNLzYMdLINaWoLZ$wNDn0oo2xwsQ1qEabRfo8lAOCKnbEin3IZGfQRZ7.V4zNR.tjNTEeW4W8ekdHoUXOTtKwFUXzOjzC/uJKjowr."; 
  };
  # Sudo sans mot de passe (VM de test uniquement)
  # security.sudo.wheelNeedsPassword = false;
}