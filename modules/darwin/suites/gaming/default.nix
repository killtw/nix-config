# Gaming Suite - Gaming applications and tools
{ lib, config, namespace, ... }:

with lib;

let
  cfg = config.${namespace}.suites.gaming;
in
{
  options.${namespace}.suites.gaming.enable = mkEnableOption "gaming suite";

  config = mkIf cfg.enable {
    homebrew = {
      casks = [
        "sony-ps-remote-play"
        "steam"
      ];
    };
  };
}
