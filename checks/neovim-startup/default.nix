{ inputs, lib, runCommand, vimPlugins, coreutils }:

let
  generations = lib.unique (map (home: home.activationPackage.outPath)
    (builtins.attrValues inputs.self.homeConfigurations));
in
runCommand "check-neovim-startup" { meta.platforms = [ "aarch64-darwin" ]; } ''
  for generation in ${lib.escapeShellArgs generations}; do
    export HOME=$(mktemp -d) XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME
    XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_HOME="$HOME/.local/share"
    XDG_CACHE_HOME="$HOME/.cache" XDG_STATE_HOME="$HOME/.local/state"
    mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME/nvim/lazy"
    ln -s "$generation/home-files/.config/nvim" "$XDG_CONFIG_HOME/nvim"
    ln -s "$generation/home-files/.local/share/nvim/site" "$XDG_DATA_HOME/nvim/site"

    # lazyvim-nix leaves these three plugins for lazy.nvim to clone on first use.
    cp -rs ${vimPlugins.gbprod-nord} "$XDG_DATA_HOME/nvim/lazy/nord.nvim"
    cp -rs ${vimPlugins.friendly-snippets} "$XDG_DATA_HOME/nvim/lazy/friendly-snippets"
    cp -rs ${vimPlugins.blink-cmp} "$XDG_DATA_HOME/nvim/lazy/blink.cmp"
    export GIT_ALLOW_PROTOCOL="" GIT_TERMINAL_PROMPT=0
    if ! ${coreutils}/bin/timeout 30 "$generation/home-path/bin/nvim" --headless -i NONE \
      '+lua assert(require("trouble").statusline({mode="symbols"}).get)' \
      '+lua require("lazy").load({plugins={"lualine.nvim"}})' \
      '+messages' '+qa!' > startup.log 2>&1 || [ -s startup.log ]; then
      cat startup.log >&2
      exit 1
    fi
  done
  touch "$out"
''
