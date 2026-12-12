# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, lib, noctalia, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = false;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    
    # detect Winslop 11
    useOSProber = true;
   
    theme = ./grub-theme;
    gfxmodeEfi = "1920x1080";
    gfxpayloadEfi = "keep";
  };

  boot.loader.efi.canTouchEfiVariables = true;

  # Host Platform
  nixpkgs.hostPlatform = "x86_64-linux";

  # Use latest kernel.
  # boot.kernelPackages = pkgs.linuxPackages_latest; # vanilla kernel
  boot.kernelPackages = pkgs.linuxPackages_xanmod_latest; # Xanmod patch kernel

  networking.hostName = "bobo"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  nix.settings.experimental-features = ["nix-command" "flakes"];  

  # script for github update
  programs.bash.interactiveShellInit = ''
  nixsync() {
      if [ -z "$1" ]; then
        echo "Usage: nixsync \"commit message\""
        return 1
      fi
      cd /etc/nixos || return 1
      git add -A
      git commit -m "$1"
      git push
    }
  ''; 

  # For flatpak
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/flatpak - - - - ${pkgs.flatpak}/bin/flatpak"
  ];
  
  # enable battery limiter
  hardware.asus.battery = {
    chargeUpto = 60;   # Maximum level of charge for your battery, as a percentage.
    enableChargeUptoScript = true; # Whether to add charge-upto to environment.systemPackages. `charge-upto 85` temporarily sets the charge limit to 85%.
  };
 
  # Enable OpenGL
  hardware.graphics = {
     enable = true;
     enable32Bit = true;
  };

  # enable bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;  # optional, turns it on at boot
  };
  # services.blueman.enable = true;  # optional, gives you a tray applet/CLI fallback

  # Enable NVIDIA Drivers and Optimus-Prime
  services.xserver.videoDrivers = ["nvidia"];
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    nvidiaPersistenced = true;    

    prime = {
      offload = {
	enable = true;
	enableOffloadCmd = true;
      };

      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  specialisation = {
    trve-gamer.configuration = {
       hardware.nvidia = {
         prime.sync.enable = lib.mkForce true;
	 prime.offload = {
	   enable = lib.mkForce false;
	   enableOffloadCmd = lib.mkForce false;
	 };
       };
    };
  };
  
  # Niri Vram fix
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text = builtins.toJSON {
    rules = [
      {
        pattern = {
          feature = "procname";
          matches = "niri";
        };
        profile = "Limit Free Buffer Pool On Wayland Compositors";
      }
    ];
    profiles = [
      {
        name = "Limit Free Buffer Pool On Wayland Compositors";
        settings = [
          {
            key = "GLVidHeapReuseRatio";
            value = 0;
          }
        ];
      }
    ];
  };

  services.lact.enable = true;
  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

 #############################
 ##  NIRI + NOCTALIA SETUP  ##
 #############################

  programs.niri.enable = true;
  services.displayManager.defaultSession = lib.mkForce "niri";
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    users."bobo" = { pkgs, ... }: {
      imports = [
        inputs.noctalia.homeModules.default
      ];

      programs.noctalia = {
        enable = true;

        settings = { # This may also be a string or path to a .toml file.
          theme = {
            mode = "dark";
            source = "builtin";
            builtin = "Catppuccin";
          };

          wallpaper = {
            enabled = true;
            default.path = "/path/to/wallpapers/wallpaper.png";
          };

	  layout = {
	    gap = 2;
	  };

          appearance = {
            border_width = 1;       # Set to 1 or 0 for smaller/no inner borders
            outer_border_width = 1; # Set to 0 to disable outer border rings
         };
        };
      };
      
      programs.bash = {
        enable = true;
        shellAliases = {
          rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#bobo";
          nixconfig = "sudo nano /etc/nixos/configuration.nix";
          nixflake = "sudo nano /etc/nixos/flake.nix";
          niriconfig = "sudo nano ~/.config/niri/config.kdl";
	  cleat = "clear";
        };
      };

      home.stateVersion = "26.05";
    };
  };

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
    recommendedServices.enable = true;
  };
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };

  # Set your time zone.
  time.timeZone = "Europe/Bucharest";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ro_RO.UTF-8";
    LC_IDENTIFICATION = "ro_RO.UTF-8";
    LC_MEASUREMENT = "ro_RO.UTF-8";
    LC_MONETARY = "ro_RO.UTF-8";
    LC_NAME = "ro_RO.UTF-8";
    LC_NUMERIC = "ro_RO.UTF-8";
    LC_PAPER = "ro_RO.UTF-8";
    LC_TELEPHONE = "ro_RO.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

 ################
 ##  Services  ##
 ################

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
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

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."bobo" = {
    isNormalUser = true;
    description = "bobo";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      kdePackages.kate
      thunderbird
    ];
  };

  services.hardware.openrgb.enable = true;

 ################
 ##  PROGRAMS  ##
 ################

  # Waydroid
  virtualisation.waydroid = {
    enable = true;
    package = pkgs.waydroid-nftables;
  };

  # emoji fonts
  fonts.packages = with pkgs; [
    noto-fonts-color-emoji
  ];

  programs.nix-ld.enable = true;
  
  # Install Steam
  programs.steam = {
    enable = true;
    package = pkgs.steamWithMillennium;
  };
  programs.steam.gamescopeSession.enable = true;
  programs.gamemode.enable = true;
  
  # Install firefox.
  # programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  
  # install KDE Connect
  programs.kdeconnect.enable = true;

  # appimage support
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
     vim
     wget
     pciutils
     fastfetch
     mangohud
     winetricks
     wine-staging
     protonplus
     protontricks
     lutris
     heroic
     obs-studio
     vlc
     prismlauncher
     bottles
     gimp
     openrgb
     libreoffice
     obsidian
     
     (pkgs.symlinkJoin {
       name = "zen-browser-wrapped";
       paths = [ inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default ];
       buildInputs = [ pkgs.makeWrapper ];
       postBuild = ''
         wrapProgram $out/bin/zen \
         --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath [ pkgs.libpulseaudio pkgs.alsa-lib pkgs.ffmpeg-full ]}"
       '';
     })    

     kdePackages.kdenlive
     qbittorrent
     tailscale
     vscodium
     git
     gh
     alacritty
     fuzzel
     nvtop
     lact
     xwayland-satellite
     yad
     jq
     wl-clipboard
     waydroid-helper
     itch
     intellij-idea
     #jetbrains.clion
     # CLion from the JetBrains tarball (nixpkgs' clion is marked insecure), run inside an FHS env
     (pkgs.buildFHSEnv {
       name = "clion";
       targetPkgs = pkgs: with pkgs; [
         libx11 libxext libxrender libxtst libxi libxrandr libxcursor
         libxinerama libxxf86vm libxfixes libxcomposite libxdamage libxcb
         libxkbcommon fontconfig freetype zlib libGL alsa-lib
         glib gtk3 cairo pango atk gdk-pixbuf nss nspr libdrm
         icu openssl krb5 lttng-ust
         gcc cmake gdb gnumake
       ];
       runScript = "/home/bobo/Documents/clion-2026.3.0.3/bin/clion";
     })
     valgrind

     webkitgtk_6_0     
     adw-gtk3
     kdePackages.qt6ct

     # media codecs
     gst_all_1.gstreamer
     gst_all_1.gst-plugins-base
     gst_all_1.gst-plugins-good
     gst_all_1.gst-plugins-bad
     gst_all_1.gst-plugins-ugly
     gst_all_1.gst-libav        # ffmpeg-backed codecs (h264, aac, etc.)

     ffmpeg-full                # full ffmpeg with all codecs enabled

     libdvdcss                  # DVD decryption, like Nobara includes
     libdvdread
     libdvdnav
     nvidia-vaapi-driver
     # pulseaudio
     pavucontrol
     python314
     python314Packages.pip
     gcc
     javaPackages.compiler.temurin-bin.jdk-25
     brotli
     fish
     htop
  ];

  environment.sessionVariables.LIBVA_DRIVER_NAME = "nvidia";

  services = {
    asusd = {
      enable = true;
      #  enableUserService = true;
    };
    flatpak = {
      enable = true;
    };
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
