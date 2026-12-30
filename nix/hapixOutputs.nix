#: -----------------------------------------------------------------------------
#: [hapix -> hapixOutputs]
#: -----------------------------------------------------------------------------
#: Объявление дополнительных выходов `hapix`
{
  devenv = {lib, ...}: {
    key = "hapix#hapixOutputs.devenv";

    options.devenv = lib.mkOption {
      type = lib.types.submodule {
        options = {
          imports = lib.mkOption {
            type = lib.types.listOf lib.types.deferredModule;
            default = [];
            defaultText = lib.literalExpression "[]";
            description = "Модули конфигурации `devenv.sh`";
          };
          machines = lib.mkOption {
            type = lib.types.attrsOf lib.types.raw;
            default = {};
            defaultText = lib.literalExpression "{}";
            description = "Машинерии извлеченные из `flake`";
          };
        };
      };
      default = {};
      defaultText = lib.literalExpression "{}";
      description = "Выход `devenv.sh`";
    };
  };
}
