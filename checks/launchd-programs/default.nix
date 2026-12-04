{ inputs, lib, python3, runCommand }:

let
  probe = name: host: let
    c = host.config;
    user = c.system.primaryUser;
    systemJobs = lib.concatMap builtins.attrValues [ c.launchd.daemons c.launchd.agents c.launchd.user.agents ];
    checkHome = home: let
      agents = lib.filterAttrs (_: a: a.enable) home.launchd.agents;
      labels = map (j: j.serviceConfig.Label) systemJobs ++ map (a: a.config.Label) (builtins.attrValues agents);
    in assert lib.assertMsg (lib.allUnique labels) "${name}: duplicate launchd Label before plist generation";
      ''
        ${python3}/bin/python ${./programs.py} ${lib.escapeShellArg name} ${c.system.build.launchd} ${home.home.activationPackage}
      '';
  in checkHome c.home-manager.users.${user} + checkHome inputs.self.homeConfigurations."${user}@${name}".config;
in
runCommand "check-launchd-programs" { meta.platforms = [ "aarch64-darwin" ]; }
  (lib.concatStrings (lib.mapAttrsToList probe inputs.self.darwinConfigurations) + ''touch "$out"'')
