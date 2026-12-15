#: -----------------------------------------------------------------------------
#: [hapix -> modules -> devenv -> interact]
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
  yen.aspects.build-devenv = {
    at = yen.root;
    out = {sinks, ...}: {
      devenv = {
        imports = sinks.devenv;

        options.yen = O {
          type = T.submodule {
            freeformType = T.attrsOf T.raw;
          };
          default = {};
          defaultText = lib.literalExpression "{}";
          description = "Выходы `yen`";
        };
        config.yen = import self.outPath;
      };
    };
  };
}
