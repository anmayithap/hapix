#: -----------------------------------------------------------------------------
#: [hapix -> modules -> secrets -> interact]
#: -----------------------------------------------------------------------------
{
  self,
  yen,
  ...
}: {
  yen.assemblies.sops-secrets =
    yen.kits.sops-nix.bind {
      secretDirectory = self.outPath + "/.secrets";
    } {
      workstation = {
        at = yen.kinds.workstation.where {
          secrets-engine = yen.secrets-engine.sops-nix;
        };
      };
      user = {
        at = yen.kinds.user;
      };
    };
}
