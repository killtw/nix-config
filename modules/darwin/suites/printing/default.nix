# Printing Suite - Printing and design tools
{ lib, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.suites.printing;

  availableModules = [
    "bambu-studio"
    "thumbhost3mf"
  ];
in
{
  options.${namespace}.suites.printing = mkDarwinSuiteOptions "printing" availableModules;

  config = mkIf cfg.enable {
    homebrew = {
      casks = (if elem "bambu-studio" (subtractLists cfg.excludeModules cfg.modules) then [
        "bambu-studio"
      ] else []) ++ (if elem "thumbhost3mf" (subtractLists cfg.excludeModules cfg.modules) then [
        "thumbhost3mf"
      ] else []);
    };
  };
}
