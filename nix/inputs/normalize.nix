#: -----------------------------------------------------------------------------
#: [hapix -> inputs -> normalize]
#: -----------------------------------------------------------------------------
#: Идея в том, чтобы оставить для `devenv.sh` специфичный для него nixpkgs, а
#: для системных модулей (т.е. `hapix`) изолировать собственные nixpkgs `inputs`
{
  rawInputs,
  prefix ? "hapix-nixpkgs",
}: let
  prefixLength = builtins.stringLength prefix;

  aliasFor = name: let
    suffix =
      if name == prefix
      then ""
      else builtins.substring (prefixLength + 1) (builtins.stringLength name) name;
  in {
    name =
      if name == prefix
      then "nixpkgs"
      else "nixpkgs-${suffix}";
    value = rawInputs.${name};
  };

  systemInputNames = builtins.filter (
    name:
      name
      == prefix
      || (
        builtins.stringLength name
        > prefixLength + 1
        && builtins.substring 0 (prefixLength + 1) name == "${prefix}-"
      )
  ) (builtins.attrNames rawInputs);
in
  rawInputs // builtins.listToAttrs (map aliasFor systemInputNames)
