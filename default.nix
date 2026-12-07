let
  hapix = import ./nix;

  evaluated = hapix.evaluate {
    root = ./.;
    modules = [
      ./modules
    ];
  };
in
  evaluated
