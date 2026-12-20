# AI Suite - AI coding agents and assistant apps
{ lib, config, namespace, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.suites.ai;

  availableModules = [
    "chatgpt"
    "codex"
    "grok-bot"
    "orca"
    "pi-coding-agent"
    "t3-code"
  ];
in
{
  options.${namespace}.suites.ai = mkDarwinSuiteOptions "ai" availableModules;

  config = mkIf cfg.enable {
    homebrew = {
      brews = (if elem "pi-coding-agent" (subtractLists cfg.excludeModules cfg.modules) then [
        "pi-coding-agent"
      ] else []);

      casks = (if elem "chatgpt" (subtractLists cfg.excludeModules cfg.modules) then [
        "chatgpt"
      ] else []) ++ (if elem "codex" (subtractLists cfg.excludeModules cfg.modules) then [
        "codex"
      ] else []) ++ (if elem "grok-bot" (subtractLists cfg.excludeModules cfg.modules) then [
        "grok-bot"
      ] else []) ++ (if elem "orca" (subtractLists cfg.excludeModules cfg.modules) then [
        "stablyai/orca/orca"
      ] else []) ++ (if elem "t3-code" (subtractLists cfg.excludeModules cfg.modules) then [
        "t3-code"
      ] else []);
    };
  };
}
