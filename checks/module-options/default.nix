{ lib, runCommand, hello, bash }:

let
  helpers = import ../../lib/default.nix { inherit lib; inputs = {}; snowfall-inputs = {}; };
  tool = helpers.mkSystemToolOptions "test";
  checkSuite = mkSuite: let
    evaluate = config: (lib.evalModules {
      modules = [ { options = mkSuite "test" [ "git" ]; } { inherit config; } ];
    }).config;
    rejects = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
  in
    (evaluate {}).modules == [ "git" ]
    && (evaluate { excludeModules = [ "git" ]; }).excludeModules == [ "git" ]
    && rejects (evaluate { modules = [ "unknown" ]; }).modules
    && rejects (evaluate { excludeModules = [ "unknown" ]; }).excludeModules;
in
assert helpers.mkPackageWithFallback { package = tool.package.default; } hello == hello;
assert helpers.mkPackageWithFallback { package = bash; } hello == bash;
assert checkSuite helpers.mkSuiteOptions;
assert checkSuite helpers.mkDarwinSuiteOptions;
runCommand "check-module-options" {} ''touch "$out"''
