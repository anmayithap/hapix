#: -----------------------------------------------------------------------------
#: [hapix -> modules -> outputs]
#: -----------------------------------------------------------------------------
#: Определение необходимых выходов для `hapix`
{inputs, ...}: {
  imports =
    (with inputs.hapix.hapixOutputs; [
      devenv
      debug
    ])
    ++ (with inputs.den.flakeOutputs; [
      flake
      nixosConfigurations
      darwinConfigurations
      packages
    ]);
}
