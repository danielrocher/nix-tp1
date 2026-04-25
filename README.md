
# TP1

## Liens utiles

 - https://search.nixos.org/
 - https://blog.stephane-robert.info/docs/securiser/os-immuable/nixos/

## Préparation

Installer un poste d'administration sous nixOS 25.11. À partir de la machine hôte :
```bash
wget https://channels.nixos.org/nixos-25.11/latest-nixos-graphical-x86_64-linux.iso

virt-install --name nixos-admin \
  --memory 8192 --vcpus 4 \
  --disk size=80 \
  --cdrom latest-nixos-graphical-x86_64-linux.iso \
  --os-variant nixos-unstable \
  --network network=default,model=virtio \
  --graphics spice,listen=127.0.0.1 \
  --boot loader=/usr/share/OVMF/OVMF_CODE_4M.fd,loader.readonly=yes,loader.type=pflash,loader.secure=no \
  --noautoconsole
```

Une fois l'installation terminée, dans la VM d'administration :
```bash
# Générer une paire de clés SSH pour l'administration
ssh-keygen -o -a 256 -t ed25519 -f ~/.ssh/id_ed25519 -C "admin@ci"

# reporter la clé publique dans le fichier configuration.nix
# cat ~/.ssh/id_ed25519.pub
```

## Déploiement de la machine

```bash
# téléchargement de l'ISO minimal
wget https://channels.nixos.org/nixos-25.11/latest-nixos-minimal-x86_64-linux.iso

# au moment de l'installation, ne pas limiter la RAM car on est en "liveCD"
virt-install --name nixos-test \
  --memory 8192 --vcpus 4 \
  --disk size=40 \
  --cdrom latest-nixos-minimal-x86_64-linux.iso \
  --os-variant nixos-unstable \
  --network network=default,model=virtio \
  --graphics spice,listen=127.0.0.1 \
  --boot loader=/usr/share/OVMF/OVMF_CODE_4M.fd,loader.readonly=yes,loader.type=pflash,loader.secure=no \
  --noautoconsole
```


Configuration minimale dans la VM :
```bash
sudo loadkeys fr
passwd # définir un mot de passe temporaire pour installation

# Depuis mon poste
ssh nixos@192.168.222.xxx

mkdir -p ~/.config/nix/
sudo mkdir -p /root/.config/nix/
echo "experimental-features = nix-command flakes" > ~/.config/nix/nix.conf
echo "experimental-features = nix-command flakes" | sudo tee /root/.config/nix/nix.conf
```

## Installation


Dans la VM :
```bash
# recupération du tp, et extraction
git clone https://github.com/danielrocher/nix-tp1.git
cd nix-tp1

# partitionnement
sudo nix run github:nix-community/disko/latest -- \
  --mode disko \
  ./disko-config.nix


# Vérifications
lsblk -o NAME,FSTYPE,SIZE,MOUNTPOINT /dev/vda
sudo btrfs subvolume list /mnt

# création d'une configuration minimale
sudo nixos-generate-config --root /mnt

# Installation du système
sudo cp configuration.nix /mnt/etc/nixos/
sudo nixos-install

# redémarrer le système
sudo reboot

# Se connecter en ssh
ssh admin@192.168.222.xxx
```

## Ajout d'un service nginx

Modifier le fichier */etc/nixos/configuration.nix* :
```
  # Serveur web nginx (test déclaratif)
  services.nginx = {
    enable = true;
    virtualHosts."localhost" = {
      root = "/var/www/html";
      locations."/" = {
        index = "index.html";
      };
    };
  };
  # Créer la page d'accueil
  systemd.tmpfiles.rules = [
    "d /var/www/html 0755 root root -"
    "f /var/www/html/index.html 0644 root root - '<h1>Hello from NixOS!</h1>'"
  ];
```

Et activer cette configuration :
```bash
# Construire sans rien changer au système - sortie d'erreur si syntaxe incorrecte
sudo nixos-rebuild dry-build

# Build + activation immédiate
sudo nixos-rebuild switch

sudo systemctl status nginx.service
curl 127.0.0.1

# roolback
sudo nixos-rebuild switch --rollback
```

## Desktop

Créer le fichier */etc/nixos/desktop.nix* avec le contenu :
```
{ config, pkgs, ... }:
{
  # Enable networkManager
  networking.networkmanager.enable = true;

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the Cinnamon Desktop Environment.
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "fr";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Install firefox.
  programs.firefox.enable = true;

  services.qemuGuest.enable = true ;
  services.spice-vdagentd.enable = true;
}
```

Modifier le fichier */etc/nixos/configuration.nix* :
```
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./desktop.nix
    ];

```

Et activer cette configuration :
```bash
sudo nixos-rebuild switch
```

## Divers

```bash
# Créer un fichier /etc/nixos/hardware-configuration.nix
sudo nixos-generate-config
writing /etc/nixos/hardware-configuration.nix...

# roolback
sudo nixos-rebuild switch --rollback

# Garbage
sudo nix-collect-garbage --delete-older-than 7d
```

