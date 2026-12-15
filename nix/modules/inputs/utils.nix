#: -----------------------------------------------------------------------------
#: [hapix -> modules -> inputs -> utils]
#: -----------------------------------------------------------------------------
#: Вспомогательные функции модуля `inputs`
{inputs, ...}: let
  b = builtins;

  #: Вычислить наличие `input.name` в `inputs`
  derive-input-exists = input: b.hasAttr input.name inputs;
  #: Вычислить зависимость `input.name`
  derive-input-value = input:
    if input._exists
    then b.getAttr input.name inputs
    else null;
  #: Вычислить является ли `input.name` `flake`
  derive-input-is-flake = input:
    if input._value != null
    then input._value._type == "flake"
    else false;
in {
  yen.helpers.inputs = {
    inherit
      derive-input-value
      derive-input-exists
      derive-input-is-flake
      ;
  };
}
