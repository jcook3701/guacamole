# SPDX-FileCopyrightText: Copyright (c) 2026, Jared W. Cook
# SPDX-License-Identifier: AGPL-3.0-or-later
"""Check each Docker Compose stack: it parses, has services, and every service names an image or a build whose
Dockerfile is in the repository. Usage: check_compose.py COMPOSE_FILE..."""

import sys
from pathlib import Path

import yaml


def problems(compose: Path) -> list[str]:
    data = yaml.safe_load(compose.read_text(encoding="utf-8"))
    services = (data or {}).get("services")
    if not isinstance(services, dict) or not services:
        return [f"{compose}: no services"]
    found = []
    for name, service in services.items():
        build = service.get("build")
        if build is None:
            if not service.get("image"):
                found.append(f"{compose}: service {name} has neither image nor build")
            continue
        context = compose.parent / (build if isinstance(build, str) else build.get("context", "."))
        dockerfile = context / ("Dockerfile" if isinstance(build, str) else build.get("dockerfile", "Dockerfile"))
        if not dockerfile.is_file():
            found.append(f"{compose}: service {name} builds from missing {dockerfile}")
    return found


def main(paths: list[str]) -> int:
    if not paths:
        print("no compose files given", file=sys.stderr)
        return 1
    found = [line for path in paths for line in problems(Path(path))]
    for line in found:
        print(line, file=sys.stderr)
    print(f"{len(paths)} compose files checked, {len(found)} problems")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
