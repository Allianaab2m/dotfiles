# darwinConfigurations.<host>.config を受け取り，入っている package の版を返す．eval だけで済む
config:
let
  packages =
    config.environment.systemPackages
    ++ builtins.concatMap (user: user.home.packages) (builtins.attrValues config.home-manager.users);
  nameOf = p: p.pname or (builtins.parseDrvName p.name).name;
  versionOf = p: p.version or (builtins.parseDrvName p.name).version;
in
builtins.mapAttrs (_: ps: {
  version = builtins.concatStringsSep ", " (
    builtins.attrNames (builtins.groupBy (v: v) (map versionOf ps))
  );
  changelog =
    let
      c = (builtins.head ps).meta.changelog or "";
    in
    if builtins.isList c then builtins.head (c ++ [ "" ]) else c;
}) (builtins.groupBy nameOf packages)
