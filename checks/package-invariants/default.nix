{ inputs, lib, runCommand }:

let
  verify = name: host: let
    c = host.config;
    user = c.system.primaryUser;
    system = c.environment.systemPackages;
    brew = c.homebrew;
    entries = map (p: p.name) (brew.brews ++ brew.casks);
    tokens = map (s: lib.toLower (builtins.baseNameOf s)) entries;
    taps = map (p: p.name) brew.taps ++ builtins.attrNames c.nix-homebrew.taps;
    undeclared = lib.filter (s: lib.hasInfix "/" s && !(lib.elem (builtins.dirOf s) taps)) entries;
    check = condition: message: lib.assertMsg condition "${name}: ${message}";
    withinProfile = limits: packages: let
      groups = lib.groupBy (p: builtins.baseNameOf (builtins.unsafeDiscardStringContext p.outPath)) packages;
    in lib.all (ps: builtins.length ps <= (limits.${lib.getName (builtins.head ps)} or 1))
      (builtins.attrValues groups);
    checkHome = home: let
      packages = home.home.packages;
      pname = p: lib.removeSuffix "-bin" (lib.toLower (lib.getName p));
      overlap = lib.intersectLists (map pname system) (map pname packages);
      # These profiles each expose the same four store outputs to their own users.
      existing = [ "git" "nix-zsh-completions" "ripgrep" "zsh" ];
      allowed = p: lib.elem (pname p) existing && lib.any (q: q.outPath == p.outPath) system;
      brewOverlap = lib.intersectLists tokens (map pname (system ++ packages));
    in check (withinProfile { jq = 4; yq = 3; } packages) "declare each home package output once, alongside the options that enable it"
       && check (lib.all (p: !(lib.elem (pname p) overlap) || allowed p) packages)
         "system/home package overlap: ${lib.concatStringsSep ", " overlap}"
       && check (brewOverlap == []) "Homebrew/Nix overlap: ${lib.concatStringsSep ", " brewOverlap}";
  in
    assert check (withinProfile { zsh = 2; } system) "new duplicate system package output";
    assert check (lib.allUnique tokens) "duplicate Homebrew token: ${lib.concatStringsSep ", " tokens}";
    assert check (lib.allUnique (builtins.attrValues brew.masApps)) "duplicate Mac App Store ID";
    # These fully qualified casks currently rely on Homebrew resolving the tap.
    assert check (lib.all (s: lib.elem s [ "driceroland/tap/search" "saffsanity/sill/sill" ]) undeclared)
      "undeclared Homebrew tap for ${lib.concatStringsSep ", " undeclared}";
    assert checkHome c.home-manager.users.${user} && checkHome inputs.self.homeConfigurations."${user}@${name}".config;
    true;
in
assert lib.all lib.id (lib.mapAttrsToList verify inputs.self.darwinConfigurations);
runCommand "check-package-invariants" { meta.platforms = [ "aarch64-darwin" ]; } ''touch "$out"''
