{ inputs, lib, runCommand }:

let
  verify = name: host: let
    c = host.config;
    check = condition: message: lib.assertMsg condition "${name}: ${message}";
    finder = c.system.defaults.CustomUserPreferences."com.apple.desktopservices" or {};
  in
    assert check (c.networking.hostName == name) "unexpected hostName ${toString c.networking.hostName}";
    assert check (c.networking.computerName == name) "unexpected computerName ${toString c.networking.computerName}";
    assert check (!(host.options.killtw.user.hostname ? default)) "hostname must be required on each host";
    assert check (c.system.defaults.smb.NetBIOSName == null) "NetBIOSName writes can hang cfprefsd";
    assert check (c.ids.gids.nixbld == 350) "Determinate installer needs nixbld GID 350, got ${toString c.ids.gids.nixbld}";
    assert check (!c.nix-homebrew.enableRosetta) "Intel Homebrew enabled on Apple Silicon";
    assert check (lib.isString c.home-manager.backupFileExtension && c.home-manager.backupFileExtension != "") "missing Home Manager backup extension";
    assert check (finder.DSDontWriteNetworkStores or false) "Finder may write .DS_Store on network volumes";
    assert check (finder.DSDontWriteUSBStores or false) "Finder may write .DS_Store on USB volumes";
    assert check (name != "m4" || !(lib.elem "karabiner-elements" (map (app: app.name) c.homebrew.casks))) "unwanted karabiner-elements cask";
    assert check (name != "m4" || !(lib.elem "can1357/tap/omp" (map (app: app.name) c.homebrew.brews))) "obsolete can1357/tap/omp formula";
    true;
in
runCommand "check-darwin-regressions" {
  meta.platforms = [ "aarch64-darwin" ];
} (assert lib.all (result: result) (lib.mapAttrsToList verify inputs.self.darwinConfigurations); ''touch "$out"'')
