#: -----------------------------------------------------------------------------
#: [hapix -> modules -> secrets -> kits -> sops]
#: -----------------------------------------------------------------------------
#: Комплект утилит, правил для создания инфраструктуры конфигурации `sops-nix`.
#: Это отдельный движок для работы с секретами в экосистеме `nix`
{
  yen,
  lib,
  ...
}: let
  t = yen.types;

  D = lib.mkDefault;
in {
  #: --- Объявление комплекта утилит -------------------------------------------
  #: === Комплект `sops-nix`
  #: Позволяет установить на рабочую машину и домашнее окружение пользователя
  #: модули `sops-nix` с предопределенными параметрами.
  yen.kits.sops-nix = {
    #: Обобщенные параметры для всего `assembly`
    slots = {
      #: Директория с секретами репозитория
      secretDirectory = t.path;
      #: Файл для определения секретов по умолчанию
      defaultSopsFile = t.opt t.str "default.yaml";
    };
    #: Роли потребителей
    roles = {
      #: Потребитель – рабочая машина
      #: Здесь определяется конфигурация `sops-nix` на уровне системы
      workstation = {
        #: Вычисление `yen.kinds.workstation.fields.secretPath`
        provides.fields.secretPath = {
          name,
          slots,
          ...
        }:
          slots.secretDirectory + "/sops/hosts/${name}";

        cycle = {
          workstation,
          slots,
          ...
        }: let
          engine =
            if workstation.secrets-engine != null
            then workstation.secrets-engine.get {}
            else null;
        in
          if engine != null
          then {
            darwin = {
              imports = [
                engine.darwinModules.default
              ];
            };
            nixos = {
              imports = [
                engine.nixosModules.default
              ];
            };
            os = {
              sops = {
                defaultSopsFile = D (workstation.secretPath + "/${slots.defaultSopsFile}");
              };
            };
          }
          else {};
      };
      #: Потребитель – пользователь
      #: Здесь определяется конфигурация `sops-nix` на уровне домашнего
      #: окружения пользователя
      user = {
        #: Вычисление `yen.kinds.user.fields.secretPath`
        provides.fields.secretPath = {
          name,
          slots,
          ...
        }:
          slots.secretDirectory + "/sops/users/${name}";

        cycle = {
          user,
          workstation,
          slots,
          ...
        }: let
          engine =
            if workstation.secrets-engine != null
            then workstation.secrets-engine.get {}
            else null;
        in
          if engine != null
          then {
            hm = {
              imports = [
                engine.homeManagerModules.default
              ];

              sops = {
                defaultSopsFile = D (user.secretPath + "/${slots.defaultSopsFile}");
              };
            };
          }
          else {};
      };
    };

    aspects.define-sops-age-key-file-on-workstation = {
      at = yen.at.all [
        (yen.at.parent (yen.kinds.workstation.where {
          secrets-engine = yen.secrets-engine.sops-nix;
        }))
        (yen.relations.workstation-owner)
      ];

      errors = {home-directories, ...}:
        if home-directories ? sops-config-age-directory
        then []
        else [
          {
            code = "missing-required-dependency";
            error = "[hapix.secrets]: Обязательная директория `sops-config-age-directory` отсутствует в `home-directories`";
          }
        ];

      os = {home-directories, ...}: {
        sops.age.keyFile = home-directories.sops-config-age-directory.target + "/keys.txt";
      };
    };
    aspects.define-sops-age-key-file-on-hm = {
      at = yen.at.all [
        (yen.at.parent (yen.kinds.workstation.where {
          hm-builder = yen.at.exists;
          secrets-engine = yen.secrets-engine.sops-nix;
        }))
        (yen.relations.workstation-user)
      ];

      errors = {home-directories, ...}:
        lib.optionals (!(home-directories ? sops-config-directory)) [
          {
            code = "missing-required-dependency";
            error = "[hapix.secrets]: Обязательная директория `sops-config-directory` отсутствует в `home-directories`";
          }
        ]
        ++ lib.optionals (!(home-directories ? sops-config-age-directory)) [
          {
            code = "missing-required-dependency";
            error = "[hapix.secrets]: Обязательная директория `sops-config-age-directory` отсутствует в `home-directories`";
          }
        ];

      hm = {home-directories, ...}: {
        sops.age.keyFile = home-directories.sops-config-age-directory.target + "/keys.txt";
        sops.defaultSymlinkPath = home-directories.sops-config-directory.target + "/secrets";
      };
    };
    aspects.define-sops-dependencies-on-devenv = {
      at = yen.kinds.workstation.where {
        secrets-engine = yen.secrets-engine.sops-nix;
      };
      devenv = {pkgs, ...}: {
        packages = with pkgs; [
          sops
          rage
        ];
      };
    };
  };
  #: --- Определение схем ------------------------------------------------------
  #: home-fs { sops-config-directory }
  yen.home-fs.sops-config-directory = {
    users = yen.at.all [
      (yen.at.nearest yen.kinds.workstation (yen.kinds.workstation.where {
        secrets-engine = yen.secrets-engine.sops-nix;
      }))
      (yen.kinds.user.where {secretPath = yen.at.exists;})
    ];

    type = yen.fs-entry-type.directory;
    target = ".config/sops";
    keep = true;
    labels = [
      yen.fs-entry-label.secrets
      yen.fs-entry-label.sops
    ];
  };
  #: home-fs { sops-config-age-directory }
  yen.home-fs.sops-config-age-directory = {
    users = yen.at.all [
      (yen.at.nearest yen.kinds.workstation (yen.kinds.workstation.where {
        secrets-engine = yen.secrets-engine.sops-nix;
      }))
      (yen.kinds.user.where {secretPath = yen.at.exists;})
    ];

    type = yen.fs-entry-type.directory;
    target = ".config/sops/age";
    keep = true;
    labels = [
      yen.fs-entry-label.secrets
      yen.fs-entry-label.sops
    ];
  };
  #: fs-entry-label { secrets }
  yen.fs-entry-label.secrets = {};
  #: fs-entry-label { sops }
  yen.fs-entry-label.sops = {};
}
