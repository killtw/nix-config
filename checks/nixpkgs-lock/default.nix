{ lib, runCommand }:

let
  lock = lib.importJSON ../../flake.lock;
  inherit (lock) nodes;
  rootPin = nodes.${lock.root}.inputs.nixpkgs;
  isNixpkgs = _: node: lib.toLower (node.locked.repo or "") == "nixpkgs"
    || lib.toLower (node.original.repo or "") == "nixpkgs";
  references = lib.concatMap (node: lib.optional (node ? inputs.nixpkgs) node.inputs.nixpkgs)
    (builtins.attrValues nodes);
in
assert lib.assertMsg (builtins.attrNames (lib.filterAttrs isNixpkgs nodes) == [ rootPin ]
  && lib.all (ref: ref == rootPin || ref == [ "nixpkgs" ]) references)
  "flake.lock must resolve nixpkgs inputs to a single root pin";
runCommand "check-nixpkgs-lock" {} ''touch "$out"''
