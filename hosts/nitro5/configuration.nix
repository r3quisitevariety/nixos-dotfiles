{
  config,
  pkgs,
  inputs,
  user,
  ...
}: {
  nixpkgs.overlays = [inputs.bunnypkgs.overlays.default];

  # BLAZINGLY FAST ITS MEMORY SAFE GUYS
  security.sudo-rs.enable = true;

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

  services.openssh = {
    enable = true;
    openFirewall = true;
  };

  systemd.coredump.enable = false;
  boot.kernel.sysctl."kernel.core_pattern" = "/dev/null";

  imports = [
    ./hardware-configuration.nix
    inputs.musnix.nixosModules.musnix
    inputs.septabee.nixosModules.default
    inputs.bootvine.nixosModules.default
  ];

  services.bootvine.enable = true;

  programs.septabee = {
    enable = true;
    wayland-deps = true; # Install wayland only dependencies
    version = "latest"; # like [ "latest" "B_T1" "B_T2" ... ]
    offline = true; # Doesn't require downloading LLVM stuff
    #package = pkgs.septabee; # Septabee of version + wayland-deps
  };

  programs.kdeconnect.enable = true;

  musnix.enable = true;

  services.locate.enable = false;

  # for udiskie in home-manager
  services.udisks2.enable = true;

  programs.steam.enable = true;
  programs.niri.enable = true;

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = ["acpi_backlight=native"]; # fix backlight

  networking = {
    hostName = "nitro5";
    networkmanager.enable = true;
    firewall.enable = true;
    interfaces.enp43s0.wakeOnLan.enable = true;
  };

  networking.firewall.allowedTCPPorts = [8384];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        ControllerMode = "dual";
        Experimental = true;
        FastConnectable = true;
      };
      Policy.AutoEnable = true;
    };
  };

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.supportedLocales = [
    "en_CA.UTF-8/UTF-8"
    "en_US.UTF-8/UTF-8"
    "ja_JP.UTF-8/UTF-8"
    "zh_CN.UTF-8/UTF-8"
    "ko_KR.UTF-8/UTF-8"
  ];

  fonts.packages = with pkgs; [
    #inter
    noto-fonts
    #nerd-fonts.jetbrains-mono
    maple-mono.NF
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif # optional, for serif contexts
  ];

  fonts.fontconfig.defaultFonts = {
    serif = ["Noto Serif"];
    sansSerif = ["Noto Sans"];
    monospace = ["Maple Mono NF"];
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    #stops mic input from adjusting itself based on input sensitivity
    wireplumber = {
      extraConfig = {
        "10-ignore-vols" = {
          "monitor.alsa.rules" = [
            {
              matches = [{"media.class" = "Audio/Source";}];
              actions = {
                update-props = {
                  "node.ignore-session-volume" = true;
                };
              };
            }
          ];
        };
      };
    };
  };

  programs.firefox.enable = true;
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    jq
    #inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    #inputs.nixcu.packages.${pkgs.stdenv.hostPlatform.system}.default
    #inputs.ncr.packages.${pkgs.stdenv.hostPlatform.system}.default
    (inputs.incipit.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (_: {
      vendorHash = "sha256-RN5EnZ9+7hkbXuBwskT+QI3w0SpAIjcf1oIwJrJZMEw=";
    }))
    bunnyfetch
    flaccheck

    noctalia
    r2modman
    noctalia-greeter
    papirus-icon-theme
    xwayland-satellite
    wl-clipboard
    vellum

    nicotine-plus
    picard
    qbittorrent

    obsidian
    nautilus
    foot
    mpv
    proton-vpn
    keepassxc

    nwg-look
    adw-gtk3
    kdePackages.qt6ct

    kdePackages.kdenlive
    vital
    krita
    #alcom
    #unityhub
    bitwig-studio
    yabridge
    yabridgectl
    wine-staging
  ];

  programs.gpu-screen-recorder = {
    enable = true;
  };

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
    config.common = {
      default = "hyprland;gtk";
    };
  };

  services.tailscale = {
    enable = true;
    openFirewall = true;
    authKeyFile = "/run/nix-secrets/secrets/tailscale";
  };

  systemd.network.wait-online.enable = false;
  boot.initrd.systemd.network.wait-online.enable = false;

  console = {
    packages = with pkgs; [terminus_font];
    font = "ter-v24n";
  };

  # ooooo you want to change this value ooooooo
  system.stateVersion = "26.05";
}
