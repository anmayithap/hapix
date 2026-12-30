#: -----------------------------------------------------------------------------
#: [hapix -> hapixOutputs]
#: -----------------------------------------------------------------------------
#: Объявление дополнительных выходов `hapix`
{
  devenv = {lib, ...}: {
    key = "hapix#hapixOutputs.devenv";

    options.devenv = lib.mkOption {
      type = lib.types.deferredModule;
      default = {};
      defaultText = lib.literalExpression "{}";
      description = "Выход `devenv.sh`";
    };
  };
  debug = {lib, ...}: let
    debugOption = lib.mkOption {
      type = lib.types.submodule {freeformType = lib.types.lazyAttrsOf lib.types.unspecified;};
      default = {};
      defaultText = lib.literalExpression "{}";
      description = "Произвольный `debug` выход";
    };
  in {
    key = "hapix#hapixOutputs.debug";

    config.devenv.options.debug = debugOption;
    options.flake.debug = debugOption;
  };
}
