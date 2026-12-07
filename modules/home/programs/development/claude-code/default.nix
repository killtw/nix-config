# Claude Code CLI, packaged by the claude-code flake input so it tracks upstream releases
{ lib, pkgs, config, namespace, inputs, ... }:

with lib;
with lib.${namespace};

let
  cfg = config.${namespace}.programs.development.claude-code;
in
{
  options.${namespace}.programs.development.claude-code = mkDevelopmentToolOptions "Claude Code" // {
    enableAutoUpdater = mkBoolOpt false "Enable the built-in auto updater (disabled by default because Nix manages the package)";

    environmentVariables = mkAttrsOpt {} "Additional environment variables for Claude Code";
  };

  config = mkIf cfg.enable {
    home.packages = [
      (mkPackageWithFallback cfg inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default)
    ];

    home.sessionVariables = {
      DISABLE_AUTOUPDATER = if cfg.enableAutoUpdater then "0" else "1";
    } // cfg.environmentVariables;

    home.shellAliases = {
      claude-update = "nix flake update claude-code --flake ~/.config/nix";
    } // cfg.aliases;
  };
}
