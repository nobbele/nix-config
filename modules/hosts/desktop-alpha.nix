{ den, inputs, ... }:
{
  den.hosts.x86_64-linux.desktop-alpha.users.alice = {};
  
  den.aspects.desktop-alpha = {
    nixos = { pkgs, ... }: {
      imports = [
        ./desktop-alpha/_hardware.nix
      ];

      fileSystems = {
        "/".options = [ "compress=zstd" ];
        "/home".options = [ "compress=zstd" ];
        "/nix".options = [ "compress=zstd" "noatime" ];
      };

      services.btrfs.autoScrub = {
        enable = true;
        interval = "monthly";
        fileSystems = [ "/" ];
      };

      services.xserver.videoDrivers = ["nvidia"];
      hardware.nvidia.modesetting.enable = true;
      hardware.nvidia.open = true;

      hardware.graphics.enable = true;
      hardware.graphics.enable32Bit = true;
      fonts.fontconfig.enable = true;

      services.udev.packages = with pkgs; [ openocd ];
      
      users.groups.plugdev = {};
      users.users."alice".extraGroups = ["plugdev" "uinput"];

      services.printing = {
        enable = true;
        drivers = with pkgs; [
          cups-filters
          cups-browsed
        ];
      };

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      # hardware.printers = {
      #   ensurePrinters = [
      #     {
      #       name = "Canon_G600";
      #       location = "Home";
      #       deviceUri = "ipp://192.168.50.204:631/ipp/print";
      #       model = "everywhere";
      #     }
      #   ];
      #   ensureDefaultPrinter = "Canon_G600";
      # };
    };

    provides.alice = {
      includes = [ den.aspects.osu ];

      homeManager = { pkgs, ... }: let 
        dotnetPackage = (with pkgs.dotnetCorePackages; combinePackages [
          sdk_11_0
          sdk_10_0
        ]);
      in {
        home.packages = with pkgs; [
          faugus-launcher
          (inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.osu-lazer-bin.override {
            pipewire_latency = "128/44100";
          })

          gimp
          libresprite
          godot-mono

          icu.dev
          dotnetPackage

          rustup
          gcc
          probe-rs-tools
        ];

        home.sessionVariables = {
          DOTNET_ROOT = "${dotnetPackage}/share/dotnet";
        };
      };
    };
  };
}
