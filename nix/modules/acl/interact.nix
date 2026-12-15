#: -----------------------------------------------------------------------------
#: [hapix -> modules -> acl -> interact]
#: -----------------------------------------------------------------------------
{
  yen,
  lib,
  ...
}: let
  b = builtins;
  h = yen.helpers;
  A = lib.mkAfter;
in {
  yen.aspects.define-primary-users = {
    at = yen.relations.workstation-owner;
    os = {user, ...}: {
      nix.settings.trusted-users = A [
        user.userName
      ];
    };
    darwin = {user, ...}: {
      system.primaryUser = user.userName;
      users.users.${user.userName} = {
        uid = 501;
        isHidden = false;
      };
    };
  };
  yen.aspects.define-user-groups = {
    at = yen.relations.workstation-user;
    os = {
      tree,
      user,
      ...
    }: let
      groups = h.acl.user-groups tree user;
    in {
      users.groups = b.listToAttrs (
        map (group: {
          inherit (group) name;
          value = {
            inherit
              (group)
              gid
              description
              ;
            members = A [
              user.userName
            ];
          };
        })
        groups
      );
    };
    darwin = {
      tree,
      user,
      ...
    }: let
      groups = h.acl.user-groups tree user;
    in {
      users.knownGroups = map (group: group.name) groups;
    };
  };
  yen.aspects.enrich-workstation-from-environment = {
    at = yen.kinds.workstation;
    os = {workstation, ...}: {
      time.timeZone = workstation.environment.timezone.name;
    };
  };
}
