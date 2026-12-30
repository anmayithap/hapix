#: -----------------------------------------------------------------------------
#: [hapix -> nixModule -> lib]
#: -----------------------------------------------------------------------------
#: Объявление библиотеки `hapix`
{
  lib,
  hapix-lib,
  ...
}: let
  O = lib.mkOption;
  T = lib.types;
in {
  options.hapix.lib = O {
    type = T.submodule {freeformType = T.lazyAttrsOf T.unspecified;};
    description = "Вспомогательная библиотека `hapix`";

    internal = true;
    visible = true;
  };
  config.hapix.lib = hapix-lib;
}
