#: -----------------------------------------------------------------------------
#: [hapix -> modules -> input]
#: -----------------------------------------------------------------------------
#: Модуль работы с зависимостями конфигурации.
#: Позволяет определять в рамках `yen` необходимые зависимости в качестве
#: экземпляров сущности `yen.kinds.input`
{yen, ...}: let
  h = yen.helpers;
  t = yen.types;
in {
  #: --- Объявление схем -------------------------------------------------------
  #: === Вход | Зависимость
  yen.kinds.input = {
    fields = {
      #: Описание зависимости
      description = t.derive t.str (input: "Зависимость `${input.name}`");
      #: Флаг того является ли зависимость обязательной для вычисления
      required = t.opt t.bool true;

      #: Вычисляемое свойство наличия `input.name` в `inputs`
      _exists = t.derive t.bool h.inputs.derive-input-exists;
      #: Вычисляемое значение зависимости
      _value = t.derive (t.maybe t.any) h.inputs.derive-input-value;
      #: Вычисляемое значение, определяющее является ли зависимость `flake`
      _isFlake = t.derive t.bool h.inputs.derive-input-is-flake;

      #: Метод получения зависимости
      get = t.derive (t.maybe t.any) (input: _: input._value);
    };
  };
  yen.aspects.validate-input = {
    at = yen.kinds.input;
    errors = {input, ...}:
      if !input.required || input._exists
      then []
      else [
        {
          code = "missing-required-input";
          error = "[hapix.inputs]: Обязательная зависимость `${input.name}` отсутствует";
        }
      ];
  };
  yen.kinds.root.spawns.input = _: yen.input;
}
