{ inputs, lib, runCommand }:

let
  inherit (inputs.self) darwinConfigurations homeConfigurations;
  dirs = dir: builtins.attrNames (lib.filterAttrs (_: kind: kind == "directory") (builtins.readDir dir));
  hosts = dirs ../../systems/aarch64-darwin;
  homes = dirs ../../homes/aarch64-darwin;
  verify = name: let
    c = darwinConfigurations.${name}.config;
    user = c.system.primaryUser;
    account = c.users.users.${user};
    home = homeConfigurations."${user}@${name}".config;
    check = condition: lib.assertMsg condition "${name}: host/user directory or stateVersion mismatch";
    checkHome = h: h.home.username == user && h.home.homeDirectory == account.home
      && h.home.stateVersion == "26.11";
    builders = map (i: "_nixbld${toString i}") (lib.range 1 32);
    group = c.users.groups.${c.nix.settings.build-users-group};
    builderMatches = i: let u = c.users.users."_nixbld${toString i}"; in
      u.uid == 350 + i && u.gid == group.gid;
  in
    assert check (c.networking.localHostName == name && c.system.stateVersion == 4);
    assert check (user == c.killtw.user.name && account.name == user && account.home == "/Users/${user}"
      && c.nix-homebrew.user == user && builtins.attrNames c.home-manager.users == [ user ]);
    assert check (checkHome home && checkHome c.home-manager.users.${user});
    assert lib.assertMsg (c.nix.nrBuildUsers == 32 && c.nix.settings.build-users-group == "nixbld"
      && group.gid == c.ids.gids.nixbld && lib.sort builtins.lessThan builders == lib.sort builtins.lessThan group.members
      && lib.all builderMatches (lib.range 1 32) && lib.allUnique (map (u: u.uid) (builtins.attrValues c.users.users)))
      "${name}: nixbld membership, UID range or primary GID changed";
    true;
in
assert lib.assertMsg (hosts == [ "longshun" "m4" ] && builtins.attrNames darwinConfigurations == hosts
  && builtins.attrNames homeConfigurations == homes && homes == map (h: "killtw@${h}") hosts)
  "Snowfall host/home directories and flake outputs must correspond";
assert lib.all verify hosts;
runCommand "check-host-layout" { meta.platforms = [ "aarch64-darwin" ]; } ''touch "$out"''
