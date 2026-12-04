{ lib, nix, runCommand }:

let
  src = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.fileFilter (file: file.hasExt "nix") ../..;
  };
in
runCommand "check-nix-source" { nativeBuildInputs = [ (lib.getBin nix) ]; } ''
  while IFS= read -r -d "" file; do
    nix-instantiate --store dummy:// --parse "$file" > /dev/null
    if LC_ALL=C grep -q $'\r' "$file" || [ "$(tail -c 1 "$file" | od -An -tu1 | tr -d ' ')" != 10 ]; then
      echo "$file: use LF with a final newline" >&2
      exit 1
    fi
  done < <(find ${src} -type f -name '*.nix' -print0)
  touch "$out"
''
