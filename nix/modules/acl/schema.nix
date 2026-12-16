#: -----------------------------------------------------------------------------
#: [hapix -> modules -> acl -> schema]
#: -----------------------------------------------------------------------------
#: Объявление и определение схем `Access Control Layer`, ключевая идея состоит
#: в том, что пользователь через поле `yen.user.<name>.machines` получает
#: полный доступ ко всей `workstation`. Чтобы ограничить его права и возможности
#: вводится слой ACL, который через группы контролирует – кем является пользователь,
#: что может делать пользователь, что может изменять пользователь и т.д.
{yen, ...}: let
  t = yen.types;
in {
  #: --- Объявление схем -------------------------------------------------------
  #: === Окружение
  #: Задача окружения расширить требования к `workstation`, обогатить метаданными,
  #: например, информацией по временной зоне, доступным сетям и т.п.
  yen.kinds.environment = {
    fields = {
      #: Идентификатор окружения
      id = t.int;
      #: Описание окружения
      description = t.derive t.str (environment: "Окружение `${environment.name}`");
      #: Временная зона окружения
      timezone = yen.kinds.timezone;
      #: Режим отладки
      debug = t.opt t.bool false;
      #: Группы доступа, требуемые для предоставления доступа
      acl-groups = t.opt (t.listOf yen.kinds.group) [];
    };
  };
  yen.kinds.root.spawns.environment = _: yen.environment;
  yen.invariants.environment-id-must-not-be-negative = {
    E,
    ID,
  }:
    yen.sql {
      select = E;
      from = [
        (yen.facts.environment.id E ID)
      ];
      where = [
        (ID.lt 0)
      ];
    };
  yen.invariants.environment-id-must-be-unique = {
    E1,
    E2,
    ID,
  }:
    yen.sql {
      select = E1;
      from = [
        (yen.facts.environment.id E1 ID)
        (yen.facts.environment.id E2 ID)
      ];
      where = [
        (E1.neq E2)
      ];
    };
  #: === Временная зона
  yen.kinds.timezone = {};
  #: === Группа доступа
  yen.kinds.group = {
    fields = {
      #: Идентификатор группы `posix`
      #: gid имеет четкий "безопасный" диапазон – (10_000, 19_999)
      gid = t.maybe t.int;
      #: Описание группы доступа
      description = t.derive t.str (group: "Группа `${group.name}`");
      #: Метки группы доступа
      labels = t.opt (t.listOf yen.kinds.group-label) [];
      #: Группы доступа, члены которой входят в текущую группу
      members = t.opt (t.listOf yen.kinds.group) [];
    };
  };
  yen.kinds.root.spawns.group = _: yen.group;
  yen.invariants.group-gid-must-not-be-negative = {
    G,
    ID,
  }:
    yen.sql {
      select = G;
      from = [
        (yen.facts.group.gid G ID)
      ];
      where = [
        (ID.lt 0)
      ];
    };
  yen.invariants.group-gid-must-be-unique = {
    G1,
    G2,
    ID,
  }:
    yen.sql {
      select = G1;
      from = [
        (yen.facts.group.gid G1 ID)
        (yen.facts.group.gid G2 ID)
      ];
      where = [
        (G1.neq G2)
      ];
    };
  yen.invariants.group-gid-must-be-within-the-range = {
    G,
    ID,
  }:
    yen.sql {
      select = G;
      from = [
        (yen.facts.group.gid G ID)
      ];
      notExists = [
        (yen.relations.group-gid-within-the-range G ID)
      ];
    };
  yen.invariants.group-gid-requires-posix-label = {G}:
    yen.sql {
      select = G;
      from = [
        (yen.relations.group-posix-candidate G)
      ];
      notExists = [
        (yen.relations.group-posix G)
      ];
    };
  #: === Метка группы доступа
  yen.kinds.group-label = {};
  #: === Рабочая машина
  yen.kinds.workstation = {
    fields = {
      #: Окружение рабочей машины
      environment = yen.kinds.environment;
      #: Группы доступа, требуемые для представления доступа
      acl-groups = t.opt (t.listOf yen.kinds.group) [];
    };
  };
  #: === Пользователь
  yen.kinds.user = {
    fields = {
      #: Группы доступа пользователя
      acl-groups = t.opt (t.listOf yen.kinds.group) [];
    };
  };
  yen.invariants.user-gate-requires-machines = {
    U,
    M,
  }:
    yen.sql {
      select = U;
      from = [
        (yen.relations.user-gate U M)
      ];
      notExists = [
        (yen.facts.ancestor U M)
      ];
    };
  yen.invariants.user-machines-requires-gate = {
    U,
    M,
  }:
    yen.sql {
      select = U;
      from = [
        (yen.facts.kind yen.kinds.user U)
        (yen.facts.ancestor U M)
        (yen.facts.kind yen.kinds.workstation M)
      ];
      notExists = [
        (yen.relations.user-gate U M)
      ];
    };
  yen.invariants.mac-requires-single-primary-user = {
    M,
    U1,
    U2,
  }:
    yen.sql {
      select = U1;
      from = [
        (yen.facts.kind yen.kinds.mac M)
        (yen.facts.ancestor U1 M)
        (yen.facts.ancestor U2 M)
        (yen.relations.user-satisfies U1 yen.group.hapmins)
        (yen.relations.user-satisfies U2 yen.group.hapmins)
      ];
      where = [
        (U1.neq U2)
      ];
    };
  #: --- Определение схем ------------------------------------------------------
  #: timezone { UTC }
  yen.timezone.UTC = {};
  #: timezone { Europe/Moscow }
  yen.timezone."Europe/Moscow" = {};
  #: group-label { root }
  yen.group-label.root = {};
  #: group-label { user }
  yen.group-label.user = {};
  #: group-label { posix }
  yen.group-label.posix = {};
  #: group { hapmins }
  yen.group.hapmins = {
    gid = 10150;
    description = "Администраторы";
    labels = [
      yen.group-label.root
      yen.group-label.user
      yen.group-label.posix
    ];
  };
  #: group { hapsers }
  yen.group.hapsers = {
    gid = 10151;
    description = "Обычные пользователи";
    labels = [
      yen.group-label.user
      yen.group-label.posix
    ];
    members = [
      yen.group.hapmins
    ];
  };
  #: group { system }
  yen.group.system = {
    gid = 10050;
    description = "Группа доступа к полным возможностям системы";
    labels = [
      yen.group-label.user
      yen.group-label.posix
    ];
  };
  #: group { workstation }
  yen.group.workstation = {
    gid = 10051;
    description = "Группа доступа к полным возможностям рабочей машины";
    labels = [
      yen.group-label.user
      yen.group-label.posix
    ];
    members = [
      yen.group.system
    ];
  };
}
