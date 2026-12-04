{ inputs, lib, runCommand }:

let
  wrappers = lib.unique (map (host: host.config.environment.variables.HOMEBREW_CURL_PATH)
    (builtins.attrValues inputs.self.darwinConfigurations));
in
runCommand "check-homebrew-curl" { meta.platforms = [ "aarch64-darwin" ]; } ''
  for wrapper in ${lib.escapeShellArgs wrappers}; do
    # Inspect the real libcurl request without a network connection.
    "$wrapper" -q -sS --user-agent Homebrew --libcurl request.c file:///dev/null
    grep -F 'CURLOPT_USERAGENT, "Mozilla/' request.c
  done
  touch "$out"
''
