{ inputs, lib, runCommand }:

let
  inherit (inputs.self) darwinConfigurations homeConfigurations;
  explicitSelection = profile: options: let
    missing = builtins.attrNames (lib.filterAttrs (_: suite:
      suite.enable.highestPrio == (lib.mkOptionDefault false).priority) options);
  in lib.assertMsg (missing == [])
    "${profile}: set suite enable explicitly for ${lib.concatStringsSep ", " missing}";
  checkSuite = name: present: suite: let
    members = suite.modules or [];
    excluded = suite.excludeModules or [];
  in lib.assertMsg (lib.allUnique members && lib.allUnique excluded && lib.all (m: lib.elem m members) excluded
    && lib.all (m: present m == (suite.enable && !(lib.elem m excluded))) members)
    "${name}: suite members/exclusions disagree with delivered modules";
  checkHome = name: home: let
    byName = lib.foldl' (a: b: a // b) {} (builtins.attrValues home.killtw.programs);
    suites = home.killtw.suites;
  in lib.assertMsg (suites == homeConfigurations."killtw@longshun".config.killtw.suites)
    "${name}: unexpected home suite settings"
    && lib.all (s: checkSuite "${name}/${s}" (m: byName.${m}.enable) suites.${s}) (builtins.attrNames suites);
  verify = name: host: let
    c = host.config;
    suites = c.killtw.suites;
    user = c.system.primaryUser;
    home = homeConfigurations."${user}@${name}";
    casks = map (p: p.name) c.homebrew.casks;
    brews = map (p: p.name) c.homebrew.brews;
    delivered = m: lib.elem m casks || lib.elem m brews || builtins.hasAttr m c.homebrew.masApps;
    selections = lib.mapAttrs (_: s: builtins.intersectAttrs { modules = null; excludeModules = null; } s);
  in
    assert explicitSelection name host.options.killtw.suites;
    assert explicitSelection "${user}@${name}" home.options.killtw.suites;
    assert lib.all (s: checkSuite "${name}/${s}" delivered suites.${s}) (builtins.attrNames suites);
    assert lib.assertMsg (selections suites == selections darwinConfigurations.longshun.config.killtw.suites)
      "${name}: suite members or exclusions differ between hosts";
    assert checkHome name home.config && checkHome name c.home-manager.users.${user};
    true;
in
assert lib.all lib.id (lib.mapAttrsToList verify darwinConfigurations);
runCommand "check-suite-members" { meta.platforms = [ "aarch64-darwin" ]; } ''touch "$out"''
