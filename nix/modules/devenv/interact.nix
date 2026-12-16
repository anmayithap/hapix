#: -----------------------------------------------------------------------------
#: [hapix -> modules -> devenv -> interact]
#: -----------------------------------------------------------------------------
{
  self,
  yen,
  lib,
  ...
}: let
  O = lib.mkOption;
  T = lib.types;
in {
  yen.aspects.build-devenv = {
    at = yen.root;
    out = {sinks, ...}: {
      devenv = {
        imports = sinks.devenv;

        options.yen = O {
          type = T.submodule {
            freeformType = T.attrsOf T.raw;
          };
          default = {};
          defaultText = lib.literalExpression "{}";
          description = "Выходы `yen`";
        };
        config.yen = import self.outPath;
      };
    };
  };
  yen.aspects.diff-my-hapix = {
    at = yen.root;
    devenv = {pkgs, ...}: {
      tasks."hapix:diff" = {
        description = "Получить `diff` между текущей сборкой `hapix` и последним поколением сборки системы";
        exec = ''
          set -euo pipefail

          host="''${HAPIX_HOST:-$(hostname -s)}"

          case "$(uname -s)" in
            Darwin)
              target="out.darwinConfigurations.''${host}.config.system.build.toplevel"
              ;;
            Linux)
              target="out.nixosConfigurations.''${host}.config.system.build.toplevel"
              ;;
            *)
              echo "Неподдерживаемая ОС: $(uname -s)" >&2
              exit 1
              ;;
          esac

          echo "Конфигурация: $target"

          new_system="$(
            nix build \
              --file "$DEVENV_ROOT/default.nix" \
              "$target" \
              --no-link \
              --print-out-paths
          )"

          ${lib.getExe pkgs.dix} diff /run/current-system "$new_system" --full
        '';
        showOutput = true;
      };
    };
  };
}
