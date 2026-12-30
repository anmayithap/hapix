#: -----------------------------------------------------------------------------
#: [hapix -> modules -> lib]
#: -----------------------------------------------------------------------------
#: Определение библиотеки `hapix`
{
  lib,
  inputs,
  config,
  ...
}: let
  hapix-lib = inputs.hapix.lib {inherit inputs lib config;};
in {
  imports = [
    hapix-lib.nixModule
  ];
}
