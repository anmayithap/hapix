#: -----------------------------------------------------------------------------
#: [hapix -> modules -> devenv]
#: -----------------------------------------------------------------------------
#: Модуль интеграции `devenv.sh` и `den`
{
  inputs,
  den,
  hapix,
  ...
}: let
  resolved = den.lib.aspects.resolveWithPaths "devenv" (den.lib.resolveEntity "devenv" {});
in {
  imports = [
    inputs.hapix.hapixOutputs.devenv
  ];

  den.classes.devenv.description = "Модули окружения `devenv.sh`";

  den.schema.devenv = {};
  #: Используем тот же граф, что и `flake`.
  #: devenv -> flake-system
  den.schema.devenv.includes = [
    den.policies.flake-to-systems
  ];

  devenv = {
    inherit (resolved) imports;

    debug = {
      inherit
        den
        hapix
        ;
    };
  };
}
