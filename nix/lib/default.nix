#: -----------------------------------------------------------------------------
#: [hapix -> lib]
#: -----------------------------------------------------------------------------
#: Модуль библиотечных функций `hapix`
{
  inputs,
  lib,
  config,
  ...
}: let
  b = builtins;

  inherit (config) den hapix;

  load = f:
    import f {
      inherit
        inputs
        den
        hapix
        lib
        hapix-lib
        config
        ;
    };

  hapix-lib = b.mapAttrs (_: load) {
    nixModule = ../nixModule;
  };
in
  hapix-lib
