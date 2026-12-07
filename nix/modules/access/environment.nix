#: -----------------------------------------------------------------------------
#: [hapix -> modules -> access -> environment]
#: -----------------------------------------------------------------------------
{yen, ...}: {
  yen.kinds.environment = {
    fields = {
      #: Идентификатор окружения
      id = yen.types.int;
      #: Группы доступа, требуемые для доступа к окружению
      acl-groups = yen.types.opt (yen.types.listOf yen.kinds.group) [];
    };
  };

  yen.invariants.positive-environment-id = {
    environment,
    id,
  }: {
    bad = environment;
    pos = [
      (yen.facts.environment.id environment id)
    ];
    when = [
      (id.lte 0)
    ];
  };
  yen.invariants.unique-environment-id = {
    environment1,
    environment2,
    id,
  }: {
    bad = environment1;
    pos = [
      (yen.facts.environment.id environment1 id)
      (yen.facts.environment.id environment2 id)
    ];
    when = [
      (environment1.neq environment2)
    ];
  };
}
