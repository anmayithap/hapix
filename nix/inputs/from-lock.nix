#: -----------------------------------------------------------------------------
#: [hapix -> inputs -> from-lock]
#: -----------------------------------------------------------------------------
#: Независимый `devenv.lock` парсер. Это адаптация существующего `resolve-lock.nix`
#: Source: https://github.com/cachix/devenv/blob/main/devenv-nix-backend/bootstrap/resolve-lock.nix
{
  root,
  lockFilePath ? root + "/devenv.lock",
}: let
  error = import ../lib/error.nix;

  E = error.mkErrorMessage "hapix.lib.inputs";

  lockFile = builtins.fromJSON (builtins.readFile lockFilePath);

  formatSecondsSinceEpoch = t: let
    rem = x: y: x - x / y * y;
    days = t / 86400;
    secondsInDay = rem t 86400;
    hours = secondsInDay / 3600;
    minutes = (rem secondsInDay 3600) / 60;
    seconds = rem t 60;
    z = days + 719468;
    era =
      (
        if z >= 0
        then z
        else z - 146096
      )
      / 146097;
    doe = z - era * 146097;
    yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
    y = yoe + era * 400;
    doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    mp = (5 * doy + 2) / 153;
    d = doy - (153 * mp + 2) / 5 + 1;
    m =
      mp
      + (
        if mp < 10
        then 3
        else -9
      );
    y' =
      y
      + (
        if m <= 2
        then 1
        else 0
      );
    pad = s:
      if builtins.stringLength s < 2
      then "0" + s
      else s;
  in "${toString y'}${pad (toString m)}${pad (toString d)}${pad (toString hours)}${pad (toString minutes)}${pad (toString seconds)}";

  rootSrc = {
    lastModified = 0;
    lastModifiedDate = formatSecondsSinceEpoch 0;
    outPath = root;
  };

  allNodes =
    builtins.mapAttrs (
      key: node: let
        sourceInfo =
          if key == lockFile.root
          then rootSrc
          else if node.locked.type or null == "path" && node.locked.path or null == "."
          then rootSrc
          else let
            locked = node.locked;
            isRelativePath = p: p != null && (builtins.substring 0 2 p == "./" || builtins.substring 0 3 p == "../");
            resolvedLocked =
              locked
              // (
                if locked.type or null == "path" && isRelativePath (locked.path or null)
                then {path = toString root + "/${locked.path}";}
                else {}
              )
              // (
                if locked.type or null == "git" && isRelativePath (locked.url or null)
                then {url = toString root + "/${locked.url}";}
                else {}
              );
            isLivePath =
              locked.type or null
              == "path"
              && !(locked ? narHash)
              && builtins.substring 0 1 (resolvedLocked.path or "") == "/";
            fetchedSource = fetchTree (node.info or {} // removeAttrs resolvedLocked ["dir"]);
          in
            if isLivePath
            then {
              lastModified = 0;
              lastModifiedDate = formatSecondsSinceEpoch 0;
              outPath = /. + resolvedLocked.path;
            }
            else fetchedSource;

        subdir =
          if key == lockFile.root
          then ""
          else node.locked.dir or "";
        outPath =
          sourceInfo.outPath
          + ((
              if subdir == ""
              then ""
              else "/"
            )
            + subdir);

        resolveInput = inputSpec:
          if builtins.isList inputSpec
          then getInputByPath lockFile.root inputSpec
          else inputSpec;

        getInputByPath = nodeName: path:
          if path == []
          then nodeName
          else
            getInputByPath
            (resolveInput lockFile.nodes.${nodeName}.inputs.${builtins.head path})
            (builtins.tail path);

        inputs = builtins.mapAttrs (inputName: inputSpec: allNodes.${resolveInput inputSpec}) (node.inputs or {});

        isFlake = (node.flake or true) && key != lockFile.root;
        flake =
          if isFlake
          then import (outPath + "/flake.nix")
          else null;
        outputs =
          if isFlake
          then flake.outputs (inputs // {self = result;})
          else {};

        result =
          outputs
          // sourceInfo
          // {
            inherit outPath inputs outputs sourceInfo;
            _type = "flake";
          };

        nonFlakeResult =
          sourceInfo
          // {
            inherit outPath inputs sourceInfo;
            _type = "flake";
          };
      in
        if isFlake
        then assert builtins.isFunction flake.outputs; result
        else nonFlakeResult
    )
    lockFile.nodes;

  result =
    if !(builtins.pathExists lockFilePath)
    then throw (E "${lockFilePath} does not exist; run `devenv update` first")
    else if lockFile.version >= 5 && lockFile.version <= 7
    then allNodes.${lockFile.root}
    else throw (E "lock file '${lockFilePath}' has unsupported version ${toString lockFile.version}");
in {
  inputs =
    result.inputs or {}
    // {
      self = result;
    };
}
