#: -----------------------------------------------------------------------------
#: [hapix -> modules -> machines -> schema]
#: -----------------------------------------------------------------------------
#: Определение и объявление схем для топологии различных машин.
#: Вдохновлено стандартным модулем `yen – std.modules.all`.
#: Судя по архитектуре `yen` невозможно переопределить тип поля в уже определенной
#: схеме, поэтому решил сделать собственную реализацию.
{
  yen,
  lib,
  ...
}: let
  t = yen.types;
in {
  #: --- Объявление схем -------------------------------------------------------
  #: === Система
  yen.kinds.system = {
    fields = {
      #: Признак принадлежности к области машин для `linux`, в ином случае `darwin`
      isLinux = t.bool;
    };
  };
  #: === Основной канал `nixpkgs`
  yen.kinds.channel = {
    extends = yen.kinds.input;
  };
  yen.aspects.validate-channel = {
    at = yen.kinds.channel;
    errors = {channel, ...}: let
      input = channel.get {};
    in
      if input != null && input ? lib && input.lib ? version
      then []
      else [
        {
          code = "invalid-channel";
          error = "[hapix.machines]: Канал `${channel.name}` не является каналом";
        }
      ];
  };
  #: === Движок сборки `workstation`
  #: Определяет какая зависимость необходима для сборки:
  #: 1. mac   – `nix-darwin`
  #: 2. host  – `nixpkgs`
  yen.kinds.system-builder = {
    extends = yen.kinds.input;
  };
  #: === Версия системной конфигурации
  yen.kinds.state-version = {
    fields = {
      #: Признак принадлежности версии к `nixpkgs`
      #: Например для `nix-darwin` версии определяются иначе
      isNixpkgs = t.bool;
      #: Интерпритированное значение версии на основе `state-version.<name>`
      value = t.derive t.any (instance:
        if !instance.isNixpkgs
        then lib.toInt instance.name
        else instance.name);
    };
  };
  #: === Машина
  #: Определяет любую базовую целевую машину.
  yen.kinds.machine = {
    fields = {
      #: Системная платформа машины
      system = yen.kinds.system;
      #: Основной канал `nixpkgs` используемый машиной
      channel = yen.kinds.channel;
      #: Наименование хоста машины
      hostName = t.derive t.str (instance: instance.name);
      #: Версия системной конфигурации
      stateVersion = yen.kinds.state-version;
    };

    spawns = {
      #: Создаем дочерний `scope` канала для выполнения
      #: валидации только в случае инстанцирования `machine`
      channel = machine: {
        ${machine.channel.name} = machine.channel;
      };
    };

    sinks = {
      os = {
        reduce = yen.reduce.modules;
        into = {
          nixos = {os, ...}: yen.many os;
          darwin = {os, ...}: yen.many os;
        };
        allowOrphan = true;
      };
      nixos = {
        at = yen.kinds.machine.where {system.isLinux = true;};
        reduce = yen.reduce.modules;
        allowOrphan = true;
      };
      darwin = {
        at = yen.kinds.machine.where {system.isLinux = false;};
        reduce = yen.reduce.modules;
        allowOrphan = true;
      };
    };
  };
  yen.invariants.machine-requires-compatible-state-version-and-system = {
    M,
    S,
    SV,
    SR,
    SVR,
  }:
    yen.sql {
      select = M;
      from = [
        (yen.facts.kind yen.kinds.machine M)
        (yen.facts.machine.system M S)
        (yen.facts.machine.stateVersion M SV)
        (yen.facts.system.isLinux S SR)
        (yen.facts.state-version.isNixpkgs SV SVR)
      ];
      where = [
        (SR.neq SVR)
      ];
    };
  #: === Рабочая машина
  #: Расширенная версия базовой машины с возможностью
  #: настройки специфичных для рабочей лошадки опций
  #:
  #: `workstation` именно та сущность, которая определяет
  #: создание дочерней области пользователей, `machine`
  #: по дизайну не имеет пользователей.
  yen.kinds.workstation = {
    extends = yen.kinds.machine;

    fields = {
      #: Движок сборки `workstation`
      system-builder = yen.kinds.system-builder;
    };

    spawns = {
      user = yen.matching yen.kinds.user.fields.machines yen.user;
      #: Создаем дочерний `scope` движка сборщика для выполнения
      #: валидации только в случае инстанцирования `workstation`
      system-builder = workstation: {
        ${workstation.system-builder.name} = workstation.system-builder;
      };
    };
  };
  #: === Машина MAC
  yen.kinds.mac = {
    extends = yen.kinds.workstation;

    fields = {
      #: Движок сборки `mac`
      system-builder = t.opt yen.kinds.system-builder yen.system-builder.nix-darwin;
    };
  };
  yen.aspects.validate-mac-system-builder = {
    at = yen.kinds.mac;
    errors = {mac, ...}: let
      engine = mac.system-builder.get {};
    in
      if engine != null && engine ? lib && engine.lib ? darwinSystem
      then []
      else [
        {
          code = "invalid-mac-system-builder";
          error = "[hapix.machines]: Движок сборки `${mac.system-builder.name}` не умеет собирать `mac`";
        }
      ];
  };
  yen.invariants.mac-needs-darwin-systems = {
    M,
    S,
  }:
    yen.sql {
      select = M;
      from = [
        (yen.facts.kind yen.kinds.mac M)
        (yen.facts.workstation.system M S)
        (yen.facts.system.isLinux S true)
      ];
    };
  yen.kinds.root.spawns.mac = _: yen.mac;
  #: === Пользователь рабочей машины
  yen.kinds.user = {
    fields = {
      #: Имя пользователя
      userName = t.derive t.str (instance: instance.name);
      #: Специализированный набор атрибутов для настройки целевых систем
      onSystem = t.record {
        #: Флаг создания `home` директории с помощью `nix`
        createHome = t.bool;
      };
      #: Тачки, к которым пользователь относится явно, вне ACL
      machines = t.opt t.selector yen.at.none;
    };
  };
  #: --- Определение схем ------------------------------------------------------
  #: system { aarch64-darwin }
  yen.system.aarch64-darwin.isLinux = false;
  #: channel { nixpkgs }
  yen.channel.nixpkgs = {};
  #: system-builder { nix-darwin }
  yen.system-builder.nix-darwin = {};
  #: state-version { 6 }
  yen.state-version."6" = {
    isNixpkgs = false;
  };
  #: state-version { 7 }
  yen.state-version."7" = {
    isNixpkgs = false;
  };
  #: state-version { 26.05 }
  yen.state-version."26.05" = {
    isNixpkgs = true;
  };
  #: state-version { 26.11 }
  yen.state-version."26.11" = {
    isNixpkgs = true;
  };
}
