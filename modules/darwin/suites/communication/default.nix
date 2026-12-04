# Communication Suite - Communication and messaging apps
{ lib, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.suites.communication;

  availableModules = [
    "dingtalk"
    "discord"
    "LINE"
  ];
in
{
  options.${namespace}.suites.communication = mkDarwinSuiteOptions "communication" availableModules;

  config = mkIf cfg.enable {
    homebrew = {
      casks = (if elem "dingtalk" (subtractLists cfg.excludeModules cfg.modules) then [
        "dingtalk"
      ] else []) ++ (if elem "discord" (subtractLists cfg.excludeModules cfg.modules) then [
        "discord"
      ] else []);

      masApps = (if elem "LINE" (subtractLists cfg.excludeModules cfg.modules) then {
        LINE = 539883307;
      } else {});
    };
  };
}
