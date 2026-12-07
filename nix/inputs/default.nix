#: -----------------------------------------------------------------------------
#: [hapix -> inputs]
#: -----------------------------------------------------------------------------
#: Вспомогательный модуль для вычисления общих для `devenv.sh` и `hapix` `inputs`
#: Идея в том, чтобы независимо от `entrypoint'а` реализовать общие `inputs`,
#: которые настраиваются через `devenv.sh`
{
  root,
  inputs ? null,
}: let
  locked = import ./from-lock.nix {inherit root;};

  supplied =
    if inputs == null
    then locked.inputs
    else inputs;

  rawInputs =
    supplied
    // {
      self =
        (supplied.self or {})
        // {
          outPath = root;
        };
    };
in {
  inherit rawInputs;
  hapixInputs = import ./normalize.nix {inherit rawInputs;};
}
