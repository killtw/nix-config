# AI Suite - AI coding agents
{ lib, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.suites.ai;

  # Available AI modules
  availableModules = [
    "claude-code"
  ];
in
{
  # Use the suite options helper from lib
  options.${namespace}.suites.ai = mkSuiteOptions "ai" availableModules;

  config = mkIf cfg.enable {
    ${namespace}.programs.development = {
      claude-code = mkIf (elem "claude-code" (subtractLists cfg.excludeModules cfg.modules)) {
        enable = true;
      };
    };
  };
}
