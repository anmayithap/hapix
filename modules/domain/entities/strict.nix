#: -----------------------------------------------------------------------------
#: [MODULES -> domain -> entities -> strict]
#: -----------------------------------------------------------------------------
#: Определение строгого поведения сущностей `den`, что позволяет запретить
#: объявления и определения несуществующих опций или атрибутов в рамках этих
#: сущностей.
{den, ...}: {
  den.schema.host = den.lib.strict;
  den.schema.user = den.lib.strict;
  den.schema.home = den.lib.strict;
  den.schema.flake = den.lib.strict;
  den.schema.devenv = den.lib.strict;
}
