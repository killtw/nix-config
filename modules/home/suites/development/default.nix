# Development Suite - A comprehensive development environment
{ lib, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.suites.development;

  # Available development modules
  availableModules = [
    "mise"
    "kubectl"
    "helm"
    "awscli"
    "claude-code"
  ];
in
{
  # Use the suite options helper from lib
  options.${namespace}.suites.development = mkSuiteOptions "development" availableModules;
  config = mkIf cfg.enable {
    # Enable development modules with default settings
    ${namespace}.programs = {
      development = {
        mise = mkIf (elem "mise" (subtractLists cfg.excludeModules cfg.modules)) {
          enable = true;
        };

        kubectl = mkIf (elem "kubectl" (subtractLists cfg.excludeModules cfg.modules)) {
          enable = true;
        };

        helm = mkIf (elem "helm" (subtractLists cfg.excludeModules cfg.modules)) {
          enable = true;
        };

        claude-code = mkIf (elem "claude-code" (subtractLists cfg.excludeModules cfg.modules)) {
          enable = true;
        };
      };

      cloud = {
        awscli = mkIf (elem "awscli" (subtractLists cfg.excludeModules cfg.modules)) {
          enable = true;
        };
      };
    };
  };
}
