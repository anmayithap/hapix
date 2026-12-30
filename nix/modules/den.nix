#: -----------------------------------------------------------------------------
#: [hapix -> modules -> den]
#: -----------------------------------------------------------------------------
#: Определение интеграции с `denful/den`
{
  inputs,
  den,
  hapix,
  ...
}: {
  imports =
    [
      inputs.den.flakeModules.default
    ]
    ++ (with inputs.den.flakeOutputs; [
      flake
      nixosConfigurations
      darwinConfigurations
      packages
    ])
    ++ (with inputs.hapix.hapixOutputs; [
      flakeWithDebug
    ]);

  flake.debug = {
    inherit
      den
      hapix
      ;
  };
}
