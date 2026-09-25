{ bareSubmodule, home-manager-repo, config, lib, pkgs, ... }:

# Modulized Home Manager configuration customizations.

let
  gitConfigModule = lib.types.submodule {
    options = {
      email = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Default email associated with Git.";
      };
      username = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Default user name associated with Git.";
      };
    };
  };

  persistenceModule = let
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
    other = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = "Other files to be persisted in the impermanence module format.";
    };
  in lib.types.submodule {
    options = ((builtins.mapAttrs (lib.const mkNullablePathOption) {
      browser = "Directory for persisting extensions.json, extension-settings.json.";
      kdbx = "Default Keepass file for password managers' quick access.";
      piptube = "PiPTube JAR file.";
    }) // {
      inherit other;
      syncthing = lib.mkOption {
        description = "Syncthing folder settings.";
        type = lib.types.attrsOf lib.types.anything;
        default = { };
      };
      wallpapers = lib.mkOption {
        description = "Wallpaper image files.";
        type = lib.types.listOf lib.types.path;
        default = [ ];
        apply = builtins.map builtins.toString;
      };
    });
  };

  userModule = lib.types.submodule {
    options = {
      hashedPassword = lib.mkOption {
        type = lib.types.str;
        description = "Hashed password for the user.";
      };
      autorandrProfiles = let
        autorandrModule = pkgs.callPackage "${home-manager-repo}/modules/programs/autorandr.nix" { };
      in lib.mkOption {
        type = lib.types.functionTo autorandrModule.options.programs.autorandr.profiles.type;
        default = lib.const { };
        description = "Autorandr profiles specification.";
      };
      bluemanNoNotification = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to suppress Blueman connection notifications.";
      };
      codeEditor = lib.mkOption {
        type = with lib.types; nullOr (enum [ "pulsar" "vscodium" ]);
        default = null;
        description = "Code editor to be enabled.";
      };
      containerSuffixes = lib.mkOption {
        type = with lib.types; attrsOf (listOf str);
        default = { };
        description = ''
          Attribute set of container names to their suffixes.
          `useCubicleExtension` must be true for this to take effect.
        '';
      };
      flatpak = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Attribute set of Flatpak package IDs to hash values.";
      };
      git = lib.mkOption {
        type = gitConfigModule;
        default = { };
        description = "Configurations for Git.";
      };
      global = lib.mkOption {
        type = lib.types.anything;
        readOnly = true;
        description = "Mirror of the global customization for accessing within Home Manager configuration.";
      };
      gummiTexlivePackages = lib.mkOption {
        type = with lib.types; functionTo (listOf (attrsOf anything));
        default = texlive: with texlive; [ scheme-basic texcount ];
        description = "TeX Live packages to be bundled with Gummi.";
      };
      mouseAllowedDomainRegexes = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Domain regular expressions that are excluded from Tridactyl's no mouse mode.";
      };
      ownedPorts = lib.mkOption {
        type = lib.types.listOf lib.types.int;
        default = [ ];
        description = "Ports to be blocked from other users.";
      };
      pwaProfiles = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "PWA profiles.";
      };
      stow = lib.mkOption {
        type = with lib.types; attrsOf (listOf str);
        default = { };
        description = "Attribute set of Stow directories to package names within them.";
      };
      syncthingIds = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Attribute set of device names to Syncthing IDs.";
      };
      trackedTickers = lib.mkOption {
        type = with lib.types; listOf str;
        default = [ ];
        description = "Tickers to be tracked by the Conky widget.";
      };
      useCubicleExtension = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether the browser persisting directory has a build of Cubicle to link.
          Enables the extension with the name `cubicle.xpi` under the persisting directory.
        '';
      };
      vscodiumProfiles = let
        vscodeModule = pkgs.callPackage "${home-manager-repo}/modules/programs/vscode.nix" { };
      in lib.mkOption {
        type = with lib.types; attrsOf (either (listOf str) vscodeModule.options.programs.vscode.profiles.type);
        default = { };
        apply = value: (
          if builtins.isList value
          then builtins.map (path: "file://" + builtins.toString path) value
          else value
        );
        description = ''
          Attribute set of profile names to lists of directories to use the preset profiles or full profile settings.
        '';
      };
      windowManager = lib.mkOption {
        type = lib.types.enum [ "awesome" "openbox" ];
        default = "awesome";
        description = "Window manager to use, Awesome has better multi-screen support and customization.";
      };
      persistence = lib.mkOption {
        type = persistenceModule;
        default = { };
        description = "Configurations for persisting files within user's home directory.";
      };
    };
  };
in

if bareSubmodule
then userModule
else {
  options.customization = lib.mkOption {
    type = userModule;
  };
}
