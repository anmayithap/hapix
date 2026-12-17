#: -----------------------------------------------------------------------------
#: [hapix -> modules -> home -> interact]
#: -----------------------------------------------------------------------------
{
  yen,
  lib,
  ...
}: let
  t = yen.types;
  h = yen.helpers;

  D = lib.mkDefault;
in {
  yen.aspects.define-embedded-home-manager = {
    at = yen.kinds.workstation.where {hm-builder = yen.at.exists;};
    darwin = {workstation, ...}: {
      imports = [
        (workstation.hm-builder.get {}).darwinModules.default
      ];
    };
    nixos = {workstation, ...}: {
      imports = [
        (workstation.hm-builder.get {}).nixosModules.default
      ];
    };
  };
  yen.aspects.define-home-manager-modules = {
    at = yen.at.all [
      (yen.at.parent (yen.kinds.workstation.where {hm-builder = yen.at.exists;}))
      (yen.relations.workstation-user)
    ];
    os = {
      user,
      sinks,
      ...
    }: {
      home-manager.users.${user.userName}.imports = sinks.hm;
    };
  };
  yen.aspects.enrich-home-manager = {
    at = yen.at.all [
      (yen.at.parent (yen.kinds.workstation.where {hm-builder = yen.at.exists;}))
      (yen.relations.workstation-user)
    ];
    settings = {
      useGlobalPkgs = t.opt t.bool true;
      useUserPackages = t.opt t.bool true;
      backupFileExtension = t.opt t.str "hm.bkp";
    };
    os = {
      workstation,
      settings,
      ...
    }: {
      home-manager = {
        useGlobalPkgs = D settings.useGlobalPkgs;
        useUserPackages = D settings.useUserPackages;
        backupFileExtension = D settings.backupFileExtension;
        verbose = D workstation.environment.debug;
      };
    };
    hm = {user, ...}: {
      home.stateVersion = user.onHomeManager.stateVersion.value;
      xdg.enable = D true;
      home.preferXdgDirectories = D true;
    };
    hmDarwin = {pkgs, ...}: {
      home.extraActivationPath = [
        pkgs.cctools
      ];
    };
  };
  yen.aspects.collect-home-fs = {
    at = yen.kinds.home-fs;
    hm = {home-fs, ...}: let
      isFile = home-fs.type.name == yen.fs-entry-type.file.name;
      target' = lib.removeSuffix "/" home-fs.target;
    in
      if isFile
      then {
        home.file.${target'} = {
          text = home-fs.contents;
        };
      }
      else if !isFile && home-fs.keep
      then {
        home.file."${target'}/.keep" = {
          text = "";
        };
      }
      else null;
  };
  yen.aspects.forward-home-fs = {
    at = yen.kinds.home-fs;
    home-directories = {
      home-fs,
      user,
      workstation,
      ...
    }: let
      target' = (h.machines.home-dir workstation user) + "/" + (lib.removeSuffix "/" home-fs.target);
    in
      if yen.same home-fs.type yen.fs-entry-type.directory
      then {
        ${home-fs.name} = {
          target = target';
          labels = home-fs.labels;
        };
      }
      else null;
  };
}
