#: -----------------------------------------------------------------------------
#: [hapix -> modules -> secrets -> schema]
#: -----------------------------------------------------------------------------
{yen, ...}: let
  t = yen.types;
in {
  #: --- Объявления схем -------------------------------------------------------
  #: === Движок секретов
  yen.kinds.secrets-engine = {
    extends = yen.kinds.input;
  };
  #: === Расширенная схема рабочей машины для интеграции секретов
  yen.kinds.workstation = {
    fields = {
      #: Движок для секретов
      #: Может быть опционален, если рабочая машина не использует секреты
      secrets-engine = t.maybe yen.kinds.secrets-engine;
      #: Путь секретов для рабочей машины
      #: NOTE: вычисляется автоматически, если использовать `yen.kits.sops-nix`
      secretPath = t.maybe t.path;
    };
    spawns = {
      secrets-engine = workstation:
        if workstation.secrets-engine != null
        then {
          ${workstation.secrets-engine.name} = workstation.secrets-engine;
        }
        else {};
    };
  };
  #: === Расширенная схема пользователя для интеграции секретов
  yen.kinds.user = {
    fields = {
      #: Путь секретов для пользователя
      #: NOTE: вычисляется автоматически, если использовать `yen.kits.sops-nix`
      secretPath = t.maybe t.path;
    };
  };
  #: --- Определения схем ------------------------------------------------------
  #: secrets-engine { sops-nix }
  yen.secrets-engine.sops-nix = {};
}
