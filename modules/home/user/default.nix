# User configuration module with namespace support
{ config, lib, pkgs, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.user;

  home-directory = if cfg.name == null then null else
    if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${cfg.name}" else "/home/${cfg.name}";
in
{
  options.${namespace}.user = {
    enable = mkBoolOpt false "Enable user account configuration";

    home = mkOption {
      type = types.nullOr types.str;
      default = home-directory;
      description = "The user's home directory";
    };

    name = mkOption {
      type = types.nullOr types.str;
      default = "killtw";
      description = "The user account name";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.name != null;
        message = "${namespace}.user.name must be set";
      }
      {
        assertion = cfg.home != null;
        message = "${namespace}.user.home must be set";
      }
    ];

    home = {
      homeDirectory = mkDefault cfg.home;
      username = mkDefault cfg.name;
    };

    programs.home-manager.enable = true;
  };
}
