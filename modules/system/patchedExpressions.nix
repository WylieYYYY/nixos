{

  # Patched home manager Nix expression.
  # - Adds profile folders configuation in VSCodium.
  home-manager = { pkgs, fetchFromGitHub, ... }: pkgs.srcOnly rec {
    pname = "home-manager-patched";
    version = "475da2fb56cd614867ca5609822d0423463df245";

    stdenv = pkgs.stdenvNoCC;

    src = fetchFromGitHub {
      owner = "nix-community";
      repo = "home-manager";
      rev = version;
      sha256 = "GMsuhRbsixRg99kZt8tELXirgzTHQw5YYjYPiJDjjvE=";
    };

    patches = [ ./../../patches/home-manager-vscode-profile-folders.patch ];
  };

  # Patched impermanence Nix expression.
  # - Adds `WantedBy` option for home targets.
  impermanence = { pkgs, fetchFromGitHub, ... }: pkgs.srcOnly rec {
    pname = "impermanence-patched";
    version = "fa627f4c8b8e92f58f58a73d99ee4e1304e64eb2";

    stdenv = pkgs.stdenvNoCC;

    src = fetchFromGitHub {
      owner = "nix-community";
      repo = "impermanence";
      rev = version;
      sha256 = "s0TeXWG5Ci75Y/Hzon0Z7NrN/fG773Rc54/z6oPFszQ=";
    };

    patches = [
      (pkgs.fetchpatch {
        url = "https://github.com/nix-community/impermanence/commit/a8f1e400cd87605d55f7610405ccb54a53339583.patch";
        sha256 = "jVP7d++wSI9Dble52OnNoICRVJ2DCL1EQxB3q1QBvKQ=";
      })
    ];
  };

  # Patched NUR expressions from Rycee.
  nur-rycee = { pkgs, fetchFromGitLab, ... }: pkgs.srcOnly rec {
    pname = "nur-rycee-patched";
    version = "04184c23a68bba6004113ae0a0cf54b98c9e9b4e";

    stdenv = pkgs.stdenvNoCC;

    src = fetchFromGitLab {
      owner = "rycee";
      repo = "nur-expressions";
      rev = version;
      sha256 = "RA7RHfP8ja3IXoPZqt4MI8MBY8jnkEMvN1SLZszp/nc=";
    };

    patches = [ /* Patch no longer necessary. */ ];
  };

}
