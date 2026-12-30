#: -----------------------------------------------------------------------------
#: [ROOT -> devenv]
#: -----------------------------------------------------------------------------
#: Входная точка через `devenv.sh`. Позволяет интегрировать модульную систему
#: `hapix` в вычисление `devenv.sh`.
{inputs, ...}: let
  root = ./.;

  hapix = import ./nix;
in
  (hapix.eval {
    inherit
      root
      inputs
      ;
    modules = [
      hapix.modules.default
      ./modules
    ];
  }).devenv
