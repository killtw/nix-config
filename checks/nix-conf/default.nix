{ inputs, lib, python3, runCommand }:

let
  probe = name: host: let
    c = host.config;
  in ''
    ln -sf ${c.environment.etc."nix/nix.conf".source} config/nix.conf
    ${lib.getExe c.nix.package} --offline config show auto-optimise-store > effective
    ${python3}/bin/python ${./duplicates.py} ${lib.escapeShellArg name} config/nix.conf effective
  '';
in
runCommand "check-nix-conf" { meta.platforms = [ "aarch64-darwin" ]; } (''
  mkdir config
  export NIX_CONF_DIR="$PWD/config" NIX_USER_CONF_FILES=/dev/null NIX_CONFIG= NIX_REMOTE=dummy://
'' + lib.concatStrings (lib.mapAttrsToList probe inputs.self.darwinConfigurations) + ''
  touch "$out"
'')
