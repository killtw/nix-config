{ config, lib, namespace, ... }:

with lib;

let
  cfg = config.${namespace}.programs.terminal.lazygit;
in
{
  options.${namespace}.programs.terminal.lazygit.enable = mkEnableOption "Lazygit terminal application";

  config = mkIf cfg.enable {
    programs.lazygit = {
      enable = true;
    };
  };
}
