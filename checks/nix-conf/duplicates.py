import sys
from collections import defaultdict
from pathlib import Path

host, conf, effective = sys.argv[1:]
settings = defaultdict(list)
for line in Path(conf).read_text().splitlines():
    line = line.partition("#")[0].strip()
    if not line:
        continue
    key, sep, value = line.partition("=")
    if not sep or len(key.split()) != 1:
        sys.exit(f"{host}: uninspected nix.conf directive: {key}")
    settings[key.strip()].append(" ".join(value.split()))

for key, values in settings.items():
    if len(set(values)) > 1:
        sys.exit(f"{host}: contradictory assignments for {key}: {values}")

wanted = settings.get("auto-optimise-store")
if not wanted or set(wanted) != {"false"}:
    sys.exit(f"{host}: auto-optimise-store must be consistently false, got {wanted}")

effective_value = Path(effective).read_text().strip()
if effective_value != "false":
    sys.exit(f"{host}: effective auto-optimise-store is {effective_value}, expected false")
