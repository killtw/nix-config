import os
import plistlib
import shlex
import sys
from pathlib import Path

host, system, home = sys.argv[1:]
directories = [
    Path(system, "Library/LaunchDaemons"),
    Path(system, "Library/LaunchAgents"),
    Path(system, "user/Library/LaunchAgents"),
    Path(home, "LaunchAgents"),
]
labels = set()
for directory in directories:
    for plist in directory.glob("*.plist"):
        with plist.open("rb") as stream:
            job = plistlib.load(stream)
        label = job["Label"]
        if label in labels:
            sys.exit(f"{host}: duplicate launchd label {label} in {plist}")
        labels.add(label)
        args = job.get("ProgramArguments", [])
        program = job.get("Program") or args[0]
        if program == "/bin/sh":
            # nix-darwin waits for the store before exec. Inspect the payload without running it.
            wrapper = ["/bin/wait4path", "/nix/store", "&&", "exec"]
            if len(args) != 3 or args[1] != "-c" or shlex.split(args[2])[:4] != wrapper:
                sys.exit(f"{host}/{label}: uninspected shell wrapper {args}")
            program = shlex.split(args[2])[4]
        if not program.startswith("/nix/store/") or not Path(program).is_file() or not os.access(program, os.X_OK):
            sys.exit(f"{host}/{label}: missing executable in store: {program}")
