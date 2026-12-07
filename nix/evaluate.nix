#: -----------------------------------------------------------------------------
#: [hapix -> evaluate]
#: -----------------------------------------------------------------------------
#: Общий слой вычисления модулей для различных `entrypoint'ов`, таких как
#: `devenv.sh` и `hapix`
{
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
  inputs' = inputGraph.hapixInputs;

  yen = inputs'.yen;
  yen-std = import (inputs'.yen + "/std") yen;

  nixpkgs-lib = inputs'.nixpkgs.lib;

  evaluated = yen.eval {
    args = {
      self = inputs'.self;
      inputs = inputs';
      lib = nixpkgs-lib;

      std = yen-std;
    };

    modules =
      [
        ./modules
      ]
      ++ modules;
  };
in
  evaluated
