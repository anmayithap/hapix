#: -----------------------------------------------------------------------------
#: [hapix -> modules -> machines -> interact]
#: -----------------------------------------------------------------------------
{yen, ...}: let
  h = yen.helpers;
in {
  yen.aspects.build-macs = {
    at = yen.kinds.mac;
    out = {
      mac,
      sinks,
      ...
    }: let
      engine = mac.system-builder.get {};
      channel = mac.channel.get {};
    in {
      darwinConfigurations.${mac.name} = engine.lib.darwinSystem {
        system = mac.system.name;
        modules = sinks.darwin;
        pkgs = channel.legacyPackages.${mac.system.name};
      };
    };
  };
  yen.aspects.define-users = {
    at = yen.relations.workstation-user;
    os = {
      machine,
      user,
      ...
    }: {
      users.users.${user.userName} = {
        home = h.machines.home-dir machine user;
        createHome = user.onSystem.createHome;
      };
    };
  };
  yen.aspects.enrich-state-version = {
    at = yen.kinds.machine;
    os = {machine, ...}: {
      system.stateVersion = machine.stateVersion.value;
    };
  };
}
