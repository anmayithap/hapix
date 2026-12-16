#: -----------------------------------------------------------------------------
#: [hapix -> modules -> home -> schema]
#: -----------------------------------------------------------------------------
#: Объявления и определения схем для управления домашней средой пользователя
{yen, ...}: let
  t = yen.types;
in {
  #: --- Объявления схем -------------------------------------------------------
  #: === Движок сборки `embedded` и `standalone` домашних окружений
  yen.kinds.home-builder = {
    extends = yen.kinds.input;
  };
  #: === Расширенная сущность `workstation` для работы с `embedded` домашними окружениями
  yen.kinds.workstation = {
    fields = {
      #: Движок сборки `home-manager` окружений
      hm-builder = t.opt yen.kinds.home-builder yen.home-builder.home-manager;
    };
    spawns = {
      home-builder = workstation: {
        ${workstation.hm-builder.name} = workstation.hm-builder;
      };
    };
    sinks = {
      hm = {
        reduce = yen.reduce.modules;
        allowOrphan = true;
      };
      hmLinux = {
        at = yen.kinds.workstation.where {system.isLinux = true;};
        reduce = yen.reduce.modules;
        into.hm = {hmLinux, ...}: yen.many hmLinux;
        allowOrphan = true;
      };
      hmDarwin = {
        at = yen.kinds.workstation.where {system.isLinux = false;};
        reduce = yen.reduce.modules;
        into.hm = {hmDarwin, ...}: yen.many hmDarwin;
        allowOrphan = true;
      };
    };
  };
  yen.aspects.validate-workstation-hm-builder = {
    at = yen.kinds.workstation;
    errors = {workstation, ...}: let
      engine = workstation.hm-builder.get {};
    in
      if engine != null && engine ? lib && engine.lib ? homeManagerConfiguration
      then []
      else [
        {
          code = "invalid-hm-builder";
          error = "[hapix.home]: Движок сборки `${workstation.hm-builder.name}` не умеет собирать `home-manager`";
        }
      ];
  };
  #: === Расширенная схема пользователя для работы с домашней средой
  yen.kinds.user = {
    fields = {
      #: Пространство имен для конфигурации `home-manager`
      onHomeManager = {
        #: Версия конфигурации `home-manager`
        stateVersion = yen.kinds.state-version;
      };
    };
    spawns = {
      home-fs = yen.matching yen.kinds.home-fs.fields.users yen.home-fs;
    };
    sinks = {
      hm = {
        reduce = yen.reduce.modules;
        allowOrphan = true;
      };
      hmLinux = {
        at = yen.at.nearest yen.kinds.workstation (yen.kinds.workstation.where {system.isLinux = true;});
        reduce = yen.reduce.modules;
        into.hm = {hmLinux, ...}: yen.many hmLinux;
        allowOrphan = true;
      };
      hmDarwin = {
        at = yen.at.nearest yen.kinds.workstation (yen.kinds.workstation.where {system.isLinux = false;});
        reduce = yen.reduce.modules;
        into.hm = {hmDarwin, ...}: yen.many hmDarwin;
        allowOrphan = true;
      };
    };
  };
  yen.invariants.home-manager-requires-compatible-state-version = {
    U,
    SV,
  }:
    yen.sql {
      select = U;
      from = [
        (yen.facts.kind yen.kinds.user U)
        (yen.facts.user.onHomeManager.stateVersion U SV)
        (yen.facts.state-version.isNixpkgs SV false)
      ];
    };
  #: === Сущность файловой системы домашнего окружения
  yen.kinds.home-fs = {
    fields = {
      #: Пользователи, получающие файлы/директории файловой системы
      #: Можно передать несколько или одного пользователя, по умолчанию всем.
      users = t.opt t.selector yen.at.any;

      #: Тип объекта файловой системы
      type = t.opt yen.kinds.fs-entry-type yen.fs-entry-type.directory;
      #: Целевой путь к объекту файловой системы
      #: NOTE: не нужно указывать путь домашней директории, только лишь
      #: относительную ссылку – "dev/learn" например
      target = t.str;
      #: Флаг сохранения директории, даже если там пусто.
      #: NOTE: работает только если тип – yen.fs-entry-type.directory
      keep = t.maybe t.bool;
      #: Содержимое файла.
      #: NOTE: если тип – yen.fs-entry-type.directory, то содержимое попросту
      #: игнорируется
      contents = t.maybe t.str;
      #: Метки объекта файловой системы. Удобно для фильтрации во время потребления.
      labels = t.opt (t.listOf yen.kinds.fs-entry-label) [];
    };
    sinks = {
      hm = {
        reduce = yen.reduce.modules;
        intoParent.hm = {hm, ...}: yen.many hm;
      };
    };
  };
  yen.invariants.home-fs-entry-requires-non-empty-target = {FS}:
    yen.sql {
      select = FS;
      from = [
        (yen.facts.kind yen.kinds.home-fs FS)
        (yen.facts.home-fs.target FS "")
      ];
    };
  yen.invariants.home-fs-file-requires-non-empty-contents = {FS}:
    yen.sql {
      select = FS;
      from = [
        (yen.facts.kind yen.kinds.home-fs FS)
        (yen.facts.home-fs.type FS yen.fs-entry-type.file)
        (yen.facts.home-fs.contents FS "")
      ];
    };
  yen.invariants.home-fs-file-cannot-be-keep = {FS}:
    yen.sql {
      select = FS;
      from = [
        (yen.facts.kind yen.kinds.home-fs FS)
        (yen.facts.home-fs.type FS yen.fs-entry-type.file)
        (yen.facts.home-fs.keep FS true)
      ];
    };
  yen.invariants.home-fs-directory-requires-empty-contents = {
    FS,
    C,
  }:
    yen.sql {
      select = FS;
      from = [
        (yen.facts.kind yen.kinds.home-fs FS)
        (yen.facts.home-fs.type FS yen.fs-entry-type.directory)
        (yen.facts.home-fs.contents FS C)
      ];
      where = [
        (C.neq null)
      ];
    };
  yen.invariants.home-fs-directory-must-be-keep = {FS}:
    yen.sql {
      select = FS;
      from = [
        (yen.facts.kind yen.kinds.home-fs FS)
        (yen.facts.home-fs.type FS yen.fs-entry-type.directory)
        (yen.facts.home-fs.keep FS false)
      ];
    };
  #: === Сущность типа файловой системы
  yen.kinds.fs-entry-type = {};
  #: === Сущность метки файловой системы
  yen.kinds.fs-entry-label = {};
  #: --- Определения схем ------------------------------------------------------
  #: home-builder { home-manager }
  yen.home-builder.home-manager = {};
  #: fs-entry-type { directory }
  yen.fs-entry-type.directory = {};
  #: fs-entry-type { file }
  yen.fs-entry-type.file = {};
}
