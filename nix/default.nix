#: -----------------------------------------------------------------------------
#: [hapix]
#: -----------------------------------------------------------------------------
let
  #: Функция вычисления `inputs` из `denenv.lock`
  #: На выходе предоставляет два набора `inputs`:
  #: 1. rawInputs – То как определено в `devenv`
  #: 2. hapixInputs – Модификация `rawInputs` с переопределением некоторых
  #: зависимостей.
  inputs = import ./inputs;
  #: Функция вычисления `hapix.lib`
  hapix-lib = import ./lib;

  #: Модуль для объявления `hapix` как библиотеки
  nixModule = inputs: {
    lib,
    config,
    ...
  }:
    (hapix-lib {inherit inputs lib config;}).nixModule;

  #: Встроенная модульная система `hapix`
  hapixModules.default = ./modules;

  hapixOutputs = import ./hapixOutputs.nix;

  #: Кастомный `input` для объявления необходимых на выходе
  #: наборов: `lib`, `modules` и т.д.
  hapix = {
    lib = hapix-lib;
    modules = hapixModules;
    inherit
      hapixModules
      hapixOutputs
      ;
  };

  #: Функция вычисления конфигурации, для интеграции с
  #: различными системами запуска, таких как `devenv`,
  #: `flake` и прочих.
  eval = import ./eval.nix {inherit hapix;};
in {
  lib = hapix-lib;

  inherit
    inputs
    nixModule
    hapixModules
    hapixOutputs
    eval
    ;

  modules = hapixModules;
}
