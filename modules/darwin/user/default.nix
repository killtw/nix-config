{ config, lib, pkgs, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.user;
in
{
  options.${namespace}.user = {
    name = mkStrOpt "killtw" "The user account.";
    email = mkStrOpt "killtw@gmail.com" "The email of the user.";
    fullName = mkStrOpt "Karl Li" "The full name of the user.";
    uid = mkOpt (types.nullOr types.int) 501 "The uid for the user account.";
    hostname = lib.mkOption {
      type = types.str;
      description = "The hostname for this system. Must be set in each host configuration.";
    };
  };

  config = {
    networking.hostName = cfg.hostname;
    networking.computerName = cfg.hostname;

    # Do not manage NetBIOSName via `system.defaults.smb`: on macOS 26.5 the
    # generated root-level `defaults write` can block indefinitely in cfprefsd.
    # hostName and computerName remain declaratively managed above.
    # system.defaults.smb.NetBIOSName = cfg.hostname;

    users.users.${cfg.name} = {
      uid = mkIf (cfg.uid != null) cfg.uid;
      home = "/Users/${cfg.name}";
      description = cfg.fullName;
      shell = pkgs.zsh;
    };

    nix.settings.trusted-users = ["@admin" cfg.name];
  };
}
