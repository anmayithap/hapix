#: -----------------------------------------------------------------------------
#: [hapix -> eval]
#: -----------------------------------------------------------------------------
#: Общий слой вычисления модулей для различных `entrypoint'ов`, таких как
#: `devenv.sh` и `hapix`
{hapix}: {
  root,
  inputs ? null,
  modules ? [],
}: let
  #: Расчет inputs для `hapix` модулей
  #: Граф содержит `rawInputs` самого `devenv.sh` и `hapixInputs` для модульной
  #: системы `hapix`.
  inputGraph = import ./inputs {
    inherit
      root
      inputs
      ;
  };

  #: `Alias` на конечный вариант inputs
  inputs' =
    inputGraph.hapixInputs
    // {
      inherit hapix;
    };

  evaluated = inputs'.nixpkgs.lib.evalModules {
    specialArgs = {
      inputs = inputs';
      self = inputs'.self;
    };
    modules = [
      (inputs'.import-tree modules)
    ];
  };
in {
  inherit
    (evaluated.config)
    flake
    devenv
    ;
}
