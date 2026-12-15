#: -----------------------------------------------------------------------------
#: [hapix -> modules -> acl -> utils]
#: -----------------------------------------------------------------------------
{yen, ...}: let
  user-groups = tree: user:
    tree.scopes (yen.at.rule ({G}:
      yen.sql {
        select = G;
        from = [
          (yen.relations.user-satisfies user.ref G)
          (yen.relations.group-posix G)
        ];
      }));
in {
  yen.helpers.acl = {
    inherit
      user-groups
      ;
  };
}
