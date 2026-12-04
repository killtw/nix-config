# System Suite - System utilities and tools
{ lib, pkgs, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.suites.system;

  availableModules = [
    "airbuddy"
    "betterdisplay"
    "popclip"
    "surge"
  ];
in
{
  options.${namespace}.suites.system = mkDarwinSuiteOptions "system" availableModules;

  config = mkIf cfg.enable {
    services.tailscale.enable = true;

    environment.systemPackages = with pkgs; [
      git
      ripgrep
      wget
    ];

    homebrew = {
      brews = [
        "herdr"
        "mas"
      ];

      casks = [
        "syntax-highlight"
        "itsycal"
      ] ++ (if elem "airbuddy" (subtractLists cfg.excludeModules cfg.modules) then [
        "airbuddy"
      ] else []) ++ (if elem "betterdisplay" (subtractLists cfg.excludeModules cfg.modules) then [
        "betterdisplay"
      ] else []) ++ (if elem "popclip" (subtractLists cfg.excludeModules cfg.modules) then [
        "popclip"
      ] else []) ++ (if elem "surge" (subtractLists cfg.excludeModules cfg.modules) then [
        "surge"
      ] else []);

      masApps = {
        "The Unarchiver" = 425424353;
      };
    };
  };
}
