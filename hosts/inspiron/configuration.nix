{
  pkgs,
  inputs,
  user,
  copyparty,
  lib,
  ...
}: {
  # my homelab config

  # temporary fix for immich's ml (openexr) failing to build
  nixpkgs.overlays = [
    (final: prev: {
      pythonPackagesExtensions =
        prev.pythonPackagesExtensions
        ++ [
          (pyFinal: pyPrev: {
            openexr = pyPrev.openexr.overridePythonAttrs (old: {
              pypaBuildFlags = (old.pypaBuildFlags or []) ++ ["--skip-dependency-check"];
            });
          })
        ];
    })
  ];

  users.users.${user} = {
    isNormalUser = true;
    description = user;
    shell = pkgs.fish;
    extraGroups = ["networkmanager" "wheel"];
    hashedPasswordFile = "/run/nix-secrets/secrets/password";
    packages = with pkgs; [
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN/UtQRnq46ol6gk+KU30jVoi0AIzPNryV4upRwO8k7P x3roo@proton.me"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPoXp3mhxoLIoe6zV367lTeZGDLkHZIPJqNUwPITKJqm zx"
    ];
  };
  security.sudo-rs.enable = true;

  # allows nh --target-host to work
  nix.settings = {
    trusted-users = ["root" "@wheel"];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
  };

  services.tailscale = {
    enable = true;
    openFirewall = true;
    authKeyFile = "/run/nix-secrets/secrets/tailscale";
  };

  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
    timeout = 0;
  };

  networking.hostName = "inspiron";
  networking.networkmanager.enable = true;

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    neovim
    vim
  ];

  services.immich = {
    enable = true;
    host = "0.0.0.0";
    openFirewall = true;
  };

  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };
  systemd.services.jellyfin.serviceConfig.ProtectHome =
    lib.mkForce "read-only";
  # allows jellyfin to read home directory
  systemd.tmpfiles.rules = [
    "a+ /home/onoruu - - - - u:jellyfin:--x"
    "a+ /home/onoruu/Music - - - - u:jellyfin:rx"
  ];

  # disable slskd + qbit until i get vpn working
  services.slskd = {
    enable = false;
    openFirewall = true;
    environmentFile = "/run/nix-secrets/secrets/slskd";
    user = "slskd";
    group = "slskd";
  };
  services.qbittorrent = {
    enable = false;
    webuiPort = 8090;
    torrentingPort = 8091;
    openFirewall = false;
    user = "media";
    profileDir = "/srv/copyparty/zx/downloads";
    serverConfig = {
      Preferences = {
        Downloads = {
          SavePath = "/srv/copyparty/zx/downloads";
        };
        WebUI = {
          Username = "media";
        };
      };
    };
  };
  users.users.media = {
    group = "media";
    isSystemUser = true;
    uid = 1001;
  };
  users.groups.media = {gid = 1001;};

  networking.firewall.allowedTCPPorts = [8384 4533];

  services.navidrome = {
    enable = true;
    openFirewall = true;
    settings = {
      Address = "0.0.0.0";
      MusicFolder = "/home/onoruu/Music/keepers";
      Plugins.Enabled = false;
    };
  };
  systemd.services.navidrome.serviceConfig.ProtectHome =
    lib.mkForce "read-only";

  services.karakeep = {
    enable = true;
  };

  #freshrss (not fun on nix), soulseek
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      "log-driver" = "json-file";
      "log-opts" = {
        "max-size" = "10m";
        "max-file" = "3";
      };
    };
  };

  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];

  system.stateVersion = "26.05";
}
