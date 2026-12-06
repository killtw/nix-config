# Common Suite - Essential applications for all users
{ lib, pkgs, config, namespace, ... }:

with lib;

let
  cfg = config.${namespace}.suites.common;
in
{
  options.${namespace}.suites.common.enable = mkEnableOption "common suite";

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      obsidian
    ];

    homebrew = {
      brews = [
        "bitwarden-cli"
        "mole"
      ];

      casks = [
        "arc"
        "chatgpt"
        "codex"
        "grok-bot"
        "driceroland/tap/search"
        "saffsanity/sill/sill"
        "magpie"
        "t3-code"
        "vorssaint"
        "zed"
      ];

      masApps = {
        Bitwarden = 1352778147;
      };
    };
  };
}
