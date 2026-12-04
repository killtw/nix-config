{ inputs, lib, runCommand, zsh }:

let
  probe = home: let
    c = home.config;
    files = home.activationPackage + "/home-files";
  in ''
    # The generated rc embeds the target user's home for plugins and history.
    export HOME=$(mktemp -d) TERM=dumb
    sed "s|${c.home.homeDirectory}/|$HOME/|g" ${files}/.zshrc > "$HOME/.zshrc"
    cp ${files}/.zprofile "$HOME/.zprofile"
    for startup in .zprofile .zshrc; do
      ${zsh}/bin/zsh -dfc '
        devbox() { :; }
        source "$HOME/$1"
        for dir in .local/lib/bin .local/bin; do
          if [[ ":$PATH:" != *":$HOME/$dir:"* ]]; then
            print -u2 "$1 missing $dir"
            exit 1
          fi
        done
      ' -- "$startup"
    done
  '';
in
runCommand "check-zsh-path" { meta.platforms = [ "aarch64-darwin" ]; }
  (lib.concatStrings (lib.unique (map probe (builtins.attrValues inputs.self.homeConfigurations))) + ''
    touch "$out"
  '')
