{

  # Patched home manager Nix expression.
  # - Adds profile folders configuation in VSCodium.
  home-manager = { pkgs, fetchFromGitHub, ... }: pkgs.srcOnly rec {
    pname = "home-manager-patched";
    version = "b179bde238977f7d4454fc770b1a727eaf55111c";

    stdenv = pkgs.stdenvNoCC;

    src = fetchFromGitHub {
      owner = "nix-community";
      repo = "home-manager";
      rev = version;
      sha256 = "RUkMrREjKDQrA+dA9+xZviGAxM5W1aVdyOr/bSYpHrE=";
    };

    patches = [ ./../../patches/home-manager-vscode-profile-folders.patch ];
  };

  # Patched impermanence Nix expression.
  # - Adds `WantedBy` option for home targets.
  impermanence = { pkgs, fetchFromGitHub, ... }: pkgs.srcOnly rec {
    pname = "impermanence-patched";
    version = "7b1d382faf603b6d264f58627330f9faa5cba149";

    stdenv = pkgs.stdenvNoCC;

    src = fetchFromGitHub {
      owner = "nix-community";
      repo = "impermanence";
      rev = version;
      sha256 = "03+JxvzmfwRu+5JafM0DLbxgHttOQZkUtDWBmeUkN8Y=";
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
    version = "2554c0e25259c6ab3e71dac5177f8d38f76a6e1c";

    stdenv = pkgs.stdenvNoCC;

    src = fetchFromGitLab {
      owner = "rycee";
      repo = "nur-expressions";
      rev = version;
      sha256 = "xFu9deElkBd81tRYo2yRSZQ40LDXMnVd/gO1/uELxhI=";
    };

    patches = [ /* Patch no longer necessary. */ ];
  };

}
