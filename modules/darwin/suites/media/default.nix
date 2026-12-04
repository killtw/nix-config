# Media Suite - Media and entertainment applications
{ lib, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.suites.media;

  availableModules = [
    "iina"
    "sonos"
  ];
in
{
  options.${namespace}.suites.media = mkDarwinSuiteOptions "media" availableModules;

  config = mkIf cfg.enable {
    homebrew = {
      casks = (if elem "iina" (subtractLists cfg.excludeModules cfg.modules) then [
        "iina"
      ] else []) ++ (if elem "sonos" (subtractLists cfg.excludeModules cfg.modules) then [
        "sonos"
      ] else []);
    };
  };
}
