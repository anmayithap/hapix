{inputs, ...}: let
  hapix = import ./nix;

  evaluated = hapix.evaluate {
    inherit inputs;

    root = ./.;
  };
in
  evaluated.out.devenv
