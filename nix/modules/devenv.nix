#: -----------------------------------------------------------------------------
#: [hapix -> modules -> devenv]
#: -----------------------------------------------------------------------------
{
  self,
  yen,
  lib,
  ...
}: let
  O = lib.mkOption;
  T = lib.types;
in {
  yen.kinds.root.sinks.devenv = {
    reduce = yen.reduce.modules;
    allowOrphan = true;

    into.out = {sinks, ...}: {
      devenv.imports = sinks.devenv;
    };
  };

  #: Интеграция `yen` с `devenv.sh`
  #: Здесь определяются нужные опции, которые потребляет `devenv.sh` из `yen`.
  #: Например встроить в `devenv.sh` автоматическую проверку инвариантов
  #: на основе метаданных `yen`
  yen.aspects.devenv-yen-integration = {
    at = yen.kinds.root;

    devenv = let
      fleet = import self.outPath;
    in {
      options = {
        yen = O {
          type = T.submodule {
            options = {
              ok = O {
                type = T.bool;
              };
            };
            config = {
              inherit
                (fleet)
                ok
                ;
            };
          };
          default = {};
          defaultText = lib.literalExpression "{}";
          description = "`yen` выходы, отличные от `out.devenv`";

          readOnly = true;
          internal = true;
        };
      };
    };
  };
}
