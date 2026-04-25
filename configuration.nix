{ config, lib, pkgs, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Réseau
  networking.hostName = "nixos-lab";

  # Locale et timezone
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "fr_FR.UTF-8";
  console.keyMap = "fr";

  # Paquets de base
  environment.systemPackages = with pkgs; [
    vim git htop curl tmux
  ];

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

  # SSH durci
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
      AllowTcpForwarding = false;
      AllowAgentForwarding = false;
      X11Forwarding = false;
    };
  };


  # Garbage collection automatique
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Activer flakes et nix-command
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Ne jamais changer system.stateVersion après l’installation initiale
  system.stateVersion = "25.11";
}
