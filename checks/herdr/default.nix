{ inputs, lib, python3, runCommand }:

let
  probe = host: home: let
    file = home.xdg.configFile."herdr/config.toml";
    # Redirect the configured Homebrew prefix to a test double. Never reload a live server.
    hook = lib.replaceStrings [ host.config.homebrew.prefix ] [ "$testPrefix" ] file.onChange;
  in ''
    rm -f called
    (PATH=/empty; ${hook}
    )
    if ! grep -Fx 'server reload-config' called; then
      echo 'Herdr reload did not reach the Homebrew executable with an empty PATH' >&2
      exit 1
    fi
    ${python3}/bin/python - ${file.source} <<'PY'
    import sys, tomllib
    with open(sys.argv[1], "rb") as config:
        delivery = tomllib.load(config)["ui"]["toast"]["delivery"]
    if delivery != "terminal":
        sys.exit(f"Herdr toast delivery: expected terminal, got {delivery}")
    PY
  '';
  checkHost = name: host: let
    user = host.config.system.primaryUser;
  in [
    (probe host host.config.home-manager.users.${user})
    (probe host inputs.self.homeConfigurations."${user}@${name}".config)
  ];
  probes = lib.unique (lib.concatLists (lib.mapAttrsToList checkHost inputs.self.darwinConfigurations));
in
runCommand "check-herdr" { meta.platforms = [ "aarch64-darwin" ]; } (''
  testPrefix="$PWD/brew"
  mkdir -p "$testPrefix/bin"
  cat > "$testPrefix/bin/herdr" <<'SH'
  #!/bin/sh
  printf '%s\n' "$*" > called
  SH
  chmod +x "$testPrefix/bin/herdr"
'' + lib.concatStrings probes + ''
  touch "$out"
'')
