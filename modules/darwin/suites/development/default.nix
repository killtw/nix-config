# Development Suite - Development tools and IDEs
{ lib, pkgs, config, namespace, ... }:

with lib;

let
  cfg = config.${namespace}.suites.development;
in
{
  options.${namespace}.suites.development = {
    enable = mkEnableOption "development suite";
    extraBrews = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Additional Homebrew brews for development suite";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      bun
      devbox
    ];

    homebrew = {
      brews = [
        "gh"
      ] ++ cfg.extraBrews;

      casks = [
        "dbx"
      ];
    };
  };
}
