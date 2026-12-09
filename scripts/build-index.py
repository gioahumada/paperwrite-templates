#!/usr/bin/env python3
"""Writes index.json: every package in templates/, as the store lists it."""

import hashlib
import json
import pathlib
import re
import sys
import tomllib

ROOT = pathlib.Path(__file__).resolve().parent.parent
FORMAT = 1
ID = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
VERSION = re.compile(r"^\d+\.\d+\.\d+$")


def files(folder: pathlib.Path) -> list[pathlib.Path]:
    return sorted(
        (
            path
            for path in folder.rglob("*")
            if path.is_file()
            and not any(part.startswith(".") for part in path.relative_to(folder).parts)
        ),
        key=lambda path: path.relative_to(folder).as_posix(),
    )


def digest(folder: pathlib.Path) -> tuple[str, int]:
    hash = hashlib.sha256()
    size = 0
    for path in files(folder):
        data = path.read_bytes()
        hash.update(path.relative_to(folder).as_posix().encode() + b"\0" + data + b"\0")
        size += len(data)
    return hash.hexdigest(), size


def item(folder: pathlib.Path) -> dict:
    manifest = tomllib.loads((folder / "package.toml").read_text())
    problems = []
    if manifest.get("format") != FORMAT:
        problems.append(f"format must be {FORMAT}")
    package = manifest.get("package", {})
    if package.get("id") != folder.name or not ID.match(folder.name):
        problems.append("id must match the folder and use a-z, 0-9, and hyphens")
    if not VERSION.match(package.get("version", "")):
        problems.append("version must be like 1.0.0")
    if "en" not in package.get("name", {}):
        problems.append("name needs an English entry")
    if not (folder / "LICENSE").is_file():
        problems.append("LICENSE is missing")
    if package.get("kind") == "template":
        entry = manifest.get("template", {}).get("entry", "")
        if ".." in entry or not (folder / entry).is_file():
            problems.append(f"entry {entry!r} isn't in the folder")
    if problems:
        sys.exit(f"{folder.name}: " + "; ".join(problems))
    sha256, size = digest(folder)
    listed = [
        {
            "path": path.relative_to(folder).as_posix(),
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "size": path.stat().st_size,
        }
        for path in files(folder)
    ]
    preview = next(
        (name for name in ("preview.png", "preview.svg") if (folder / name).is_file()), None
    )
    relative = folder.relative_to(ROOT).as_posix()
    return {
        "id": package["id"],
        "kind": package["kind"],
        "version": package["version"],
        "name": package["name"],
        "description": package.get("description", {}),
        "authors": package.get("authors", []),
        "license": package.get("license", ""),
        "tags": package.get("tags", []),
        "credits": package.get("credits", []),
        "order": package.get("order", 0),
        "path": relative,
        "preview": f"{relative}/{preview}" if preview else None,
        "sha256": sha256,
        "size": size,
        "files": listed,
    }


def main() -> None:
    items = [
        item(folder)
        for folder in sorted((ROOT / "templates").iterdir())
        if (folder / "package.toml").is_file()
    ]
    items.sort(key=lambda entry: (entry["order"], entry["id"]))
    index = {"format": FORMAT, "items": items}
    (ROOT / "index.json").write_text(json.dumps(index, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
