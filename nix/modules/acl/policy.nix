#: -----------------------------------------------------------------------------
#: [hapix -> modules -> acl -> policy]
#: -----------------------------------------------------------------------------
{yen, ...}: {
  #: Группа `posix`.
  #: Определяет `posix` группу по условию, что у группы определен gid и установлена
  #: метка `yen.group-label.posix`
  yen.relations.group-posix = {
    G,
    ID,
  }:
    yen.sql {
      select = yen.relations.group-posix G;
      from = [
        (yen.facts.group.gid G ID)
        (yen.facts.group.labels G yen.group-label.posix)
      ];
    };
  #: Претендент на `posix` группу
  #: У кандидата может быть установлен либо gid, либо метка `posix`
  yen.relations.group-posix-candidate = [
    ({G}:
      yen.sql {
        select = yen.relations.group-posix-candidate G;
        from = [
          (yen.facts.group.labels G yen.group-label.posix)
        ];
      })
    ({
      G,
      ID,
    }:
      yen.sql {
        select = yen.relations.group-posix-candidate G;
        from = [
          (yen.facts.group.gid G ID)
        ];
      })
  ];
  #: Идентификатор группы в диапазоне допустимых
  yen.relations.group-gid-within-the-range = {
    G,
    ID,
  }:
    yen.sql {
      select = yen.relations.group-gid-within-the-range G ID;
      from = [
        (yen.facts.group.gid G ID)
      ];
      where = [
        (ID.gte 10000)
        (ID.lte 19999)
      ];
    };
  #: `group-grants REQUIRE OWNED` – обладание группой `OWNED` удовлетворяет
  #: требованию `REQUIRE` (через `members` транзитивно).
  yen.relations.group-grants = [
    ({G}:
      yen.sql {
        select = yen.relations.group-grants G G;
        from = [
          (yen.facts.kind yen.kinds.group G)
        ];
      })
    ({
      G,
      O,
      S,
    }:
      yen.sql {
        select = yen.relations.group-grants G O;
        from = [
          (yen.facts.group.members G S)
          (yen.relations.group-grants S O)
        ];
      })
  ];
  #: `workstation-gate M REQUIRE` – доступ к рабочей машине `M` требует группу
  #: `REQUIRE` из объединения `workstation.acl-groups` и `environment.acl-groups`
  yen.relations.workstation-gate = [
    ({
      M,
      G,
    }:
      yen.sql {
        select = yen.relations.workstation-gate M G;
        from = [
          (yen.facts.workstation.acl-groups M G)
        ];
      })
    ({
      M,
      G,
      E,
    }:
      yen.sql {
        select = yen.relations.workstation-gate M G;
        from = [
          (yen.facts.workstation.environment M E)
          (yen.facts.environment.acl-groups E G)
        ];
      })
  ];
  #: `user-satisfies U REQUIRE` – у пользователя `U` есть группа `UG`, обладание
  #: которой удовлетворяет требованию `REQUIRE`
  yen.relations.user-satisfies = [
    ({
      U,
      G,
    }:
      yen.sql {
        select = yen.relations.user-satisfies U G;
        from = [
          (yen.facts.user.acl-groups U G)
        ];
      })
    ({
      U,
      G,
      UG,
    }:
      yen.sql {
        select = yen.relations.user-satisfies U G;
        from = [
          (yen.facts.user.acl-groups U UG)
          (yen.relations.group-grants G UG)
        ];
      })
  ];
  #: `workstation-gate-blocked U M REQUIRE` – требование `REQUIRE` рабочей
  #: машины `M` не выполнено для `U`
  yen.relations.workstation-gate-blocked = {
    U,
    M,
    G,
  }:
    yen.sql {
      select = yen.relations.workstation-gate-blocked U M G;
      from = [
        (yen.facts.kind yen.kinds.user U)
        (yen.relations.workstation-gate M G)
      ];
      notExists = [
        (yen.relations.user-satisfies U G)
      ];
    };
  #: `workstation-gate-blocked-any U M` – есть хотя бы одно не выполненное
  #: требование.
  yen.relations.workstation-gate-blocked-any = {
    U,
    M,
    G,
  }:
    yen.sql {
      select = yen.relations.workstation-gate-blocked-any U M;
      from = [
        (yen.relations.workstation-gate-blocked U M G)
      ];
    };
  #: `user-gate U M` – пользователь `U` имеет доступ к рабочей машине `M`
  yen.relations.user-gate = {
    U,
    M,
  }:
    yen.sql {
      select = yen.relations.user-gate U M;
      from = [
        (yen.facts.kind yen.kinds.user U)
        (yen.facts.kind yen.kinds.workstation M)
      ];
      notExists = [
        (yen.relations.workstation-gate-blocked-any U M)
      ];
    };
  #: `workstation-owner U` – пользователь `U` состоит в группе `hapmins`
  yen.relations.workstation-owner = {U}:
    yen.sql {
      select = yen.relations.workstation-owner U;
      from = [
        (yen.relations.user-satisfies U yen.group.hapmins)
      ];
    };
  #: `workstation-user U` – пользователь `U` состоит в группе `hapsers`
  yen.relations.workstation-user = {U}:
    yen.sql {
      select = yen.relations.workstation-user U;
      from = [
        (yen.relations.user-satisfies U yen.group.hapsers)
      ];
    };
}
