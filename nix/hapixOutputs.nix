#: -----------------------------------------------------------------------------
#: [hapix -> hapixOutputs]
#: -----------------------------------------------------------------------------
#: Объявление дополнительных выходов `hapix`
let
  debugOption = lib:
    lib.mkOption {
      type = lib.types.submodule {freeformType = lib.types.lazyAttrsOf lib.types.unspecified;};
      default = {};
      defaultText = lib.literalExpression "{}";
      description = "Произвольный `debug` выход";
    };
in {
  devenv = {lib, ...}: {
    key = "hapix#hapixOutputs.devenv";

    imports = [
      ({lib, ...}: {
        config.devenv.options = {
          debug = debugOption lib;
        };
      })
    ];

    options.devenv = lib.mkOption {
      type = lib.types.deferredModule;
      default = {};
      defaultText = lib.literalExpression "{}";
      description = "Выход `devenv.sh`";
    };
  };
  flakeWithDebug = {lib, ...}: {
    key = "hapix#hapixOutputs.flakeWithDebug";

    options.flake = {
      debug = debugOption lib;
    };
  };
}
