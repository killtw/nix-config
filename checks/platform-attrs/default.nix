{ lib, runCommand, ripgrep }:

let
  src = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.fileFilter (file: file.hasExt "nix") ../..;
  };
in
runCommand "check-platform-attrs" { nativeBuildInputs = [ ripgrep ]; } ''
  if rg -n '\b(pkgs|stdenv)\s*\.\s*system\b' ${src}; then
    echo 'Use stdenv.hostPlatform.system to identify the host system' >&2
    exit 1
  else
    test "$?" = 1
  fi
  touch "$out"
''
