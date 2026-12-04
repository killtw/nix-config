{ inputs, lib, python3, runCommand, writeText }:

let
  targets = home: map (f: f.target) (builtins.attrValues (lib.filterAttrs (_: f: f.enable) home.home.file));
  manifest = lib.mapAttrs (name: host: let
    user = host.config.system.primaryUser;
  in {
    integrated = targets host.config.home-manager.users.${user};
    standalone = targets inputs.self.homeConfigurations."${user}@${name}".config;
  }) inputs.self.darwinConfigurations;
in
runCommand "check-home-targets" { meta.platforms = [ "aarch64-darwin" ]; } ''
  ${python3}/bin/python - ${writeText "home-targets.json" (builtins.toJSON manifest)} <<'PY'
  import json, posixpath, sys, unicodedata

  for host, profiles in json.load(open(sys.argv[1])).items():
      for profile, targets in profiles.items():
          owners = {}
          for target in targets:
              path = unicodedata.normalize("NFD", posixpath.normpath(target)).casefold()
              if path.startswith(("/", "../")) or path in (".", ".."):
                  sys.exit(f"{host}/{profile}: invalid home target {target}")
              if path in owners:
                  sys.exit(f"{host}/{profile}: overlapping targets {owners[path]} and {target}")
              owners[path] = target
          for path, target in owners.items():
              parent = posixpath.dirname(path)
              while parent:
                  if parent in owners:
                      sys.exit(f"{host}/{profile}: {owners[parent]} also owns parent of {target}")
                  parent = posixpath.dirname(parent)
  PY
  touch "$out"
''
