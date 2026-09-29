{ home-manager-repo, config, lib, pkgs, ... }:

# Modulized NixOS configuration customizations.

let
  overlayType = lib.mkOptionType {
    name = "nixpkgs-overlay";
    description = "nixpkgs overlay";
    check = lib.isFunction;
    merge = lib.mergeOneOption;
  };

  userModule = pkgs.callPackage ./user/customization.nix {
    inherit home-manager-repo;
    bareSubmodule = true;
  };

  isolatedEntryModule = lib.types.submodule {
    options = {
      user = lib.mkOption {
        type = lib.types.str;
        description = "Login name of the isolated user.";
      };
      entryName = lib.mkOption {
        type = lib.types.str;
        description = "Display name of the entry in application menus.";
      };
      command = lib.mkOption {
        type = lib.types.str;
        description = "Command to be executed by the isolated user.";
      };
    };
  };

  isolatedModule = lib.types.submodule {
    options = {
      entries = lib.mkOption {
        type = with lib.types; functionTo (listOf isolatedEntryModule);
        default = lib.const [ ];
        description = "Function yielding a list of isolated entries.";
      };
      nftOutputRules = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Additional NFTables output rules.";
      };
    };
  };

  globalPersistenceModule = let
    mkNullablePathOption = description: lib.mkOption {
      inherit description;
      type = lib.types.nullOr lib.types.path;
      default = null;
      apply = path: (
        if path == null
        then null
        else builtins.toString path
      );
    };
  in lib.types.submodule {
    options = {
      boot = lib.mkOption {
        type = lib.types.submodule {
          options = {
            efi = mkNullablePathOption "Path to the EFI mount point, typically under `grub` path and named `efi`.";
            grub = mkNullablePathOption "GRUB boot directory.";
          };
        };
        default = { };
      };
      machineState = mkNullablePathOption "Directory for machine-specific states such as authentication.";
      root = mkNullablePathOption "Directory for system user data.";
      wallpaper = mkNullablePathOption "Display manager background image file.";
    };
  };

  globalModule = lib.types.submodule {
    options = {
      allowedUnfreePackages = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Unfree package names to allow.";
      };
      nixpkgsOverlays = lib.mkOption {
        type = lib.types.listOf overlayType;
        default = [ ];
        description = "List of overlays to apply to Nixpkgs.";
      };
      isolated = lib.mkOption {
        type = isolatedModule;
        default = { };
        description = "Configurations for isolating execution to another user.";
      };
      pinnedKernelPkgs = lib.mkOption {
        type = lib.types.submodule {
          options = {
            rev = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Revision of the pinned Nixpkgs archive to be used for kernel packages.";
            };
            sha256 = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Hash value for the pinned Nixpkgs archive to be used for kernel packages.";
            };
          };
        };
        default = { };
      };
      network = lib.mkOption {
        type = lib.types.submodule {
          options = {
            dns = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "A list of DNS server addresses with optional domain fragments.";
            };
            dnssecExcludes = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "A list of domains to be excluded from DNSSEC.";
            };
            hostname = lib.mkOption {
              type = lib.types.str;
              default = "nixos";
              description = "Host name to be registered.";
            };
          };
        };
        default = { };
      };
      persistence = lib.mkOption {
        type = globalPersistenceModule;
        default = { };
        description = "Configurations for persisting files.";
      };
      swapDevicePartUuid = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Swap partition's UUID for encryption.";
      };
      trustedPublicKeys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "List of public keys used to sign binary caches.";
      };
      trustedSubstituters = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "List of binary cache URLs that non-root users can use.";
      };
    };
  };
in

{

  options.customization = {
    users = lib.mkOption {
      type = with lib.types; attrsOf (either userModule path);
      default = { };
      apply = builtins.mapAttrs (_: value:
        value // { inherit (config.customization) global; }
      );
      description = ''
        Path to the user's `home.nix` configuration file.
        Or a configuration module for the included Home Manager configurations,
        for which the module can be found in `user/customization.nix`.
      '';
    };
    global = lib.mkOption {
      type = globalModule;
      default = { };
      description = "Global configurations readable by all users.";
    };
  };

}
