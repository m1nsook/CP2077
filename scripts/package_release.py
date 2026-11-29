#!/usr/bin/env python3
"""Package exactly one Cyberpunk 2077 mod for a standalone GitHub Release."""

import argparse
import hashlib
import json
import re
import subprocess
from pathlib import Path, PurePosixPath
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

INSTALL_DIRS = {"bin", "r6", "archive", "red4ext", "engine", "mods", "dlc"}
VERSION = re.compile(r"v\d+\.\d+\.\d+(?:-[A-Za-z0-9]+(?:[.-][A-Za-z0-9]+)*)?\Z")
IGNORED_EXTENSIONS = {".log", ".bak", ".tmp"}
IGNORED_NAMES = {"db.json", ".gitkeep"}


def tracked_install_files(mod: str) -> list[PurePosixPath]:
    """Use the Git index; never package untracked player saves/configuration."""
    output = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--", f"{mod}/"]
    ).decode("utf-8")
    paths = []
    for name in output.split("\0"):
        if not name:
            continue
        path = PurePosixPath(name)
        if (
            len(path.parts) < 3
            or path.parts[0] != mod
            or path.parts[1] not in INSTALL_DIRS
            or path.name in IGNORED_NAMES
            or path.suffix.lower() in IGNORED_EXTENSIONS
        ):
            continue
        if not Path(name).is_file():
            raise FileNotFoundError(f"Tracked install file is missing: {name}")
        paths.append(path)
    return sorted(paths, key=str)


def tracked_source_files(mod: str) -> list[PurePosixPath]:
    """A non-installable translator ZIP, preserving only checked-in source files."""
    output = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--", f"{mod}/"]
    ).decode("utf-8")
    result = []
    for name in output.split("\0"):
        if not name:
            continue
        path = PurePosixPath(name)
        if len(path.parts) < 2 or path.parts[0] != mod or path.name in IGNORED_NAMES:
            continue
        if not Path(name).is_file():
            raise FileNotFoundError(f"Tracked translation source file is missing: {name}")
        result.append(path)
    return sorted(result, key=str)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as src:
        for chunk in iter(lambda: src.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def normalize_version(version: str) -> str:
    """Allow either 1.0.0 or v1.0.0; release tags always use the v prefix."""
    normalized = version.strip()
    if not normalized.startswith("v"):
        normalized = "v" + normalized
    if not VERSION.fullmatch(normalized):
        raise ValueError("Version must look like 1.0.0, v1.0.0, or 1.0.0-dev.1")
    return normalized


def normalize_nexus_id(value: str) -> str:
    value = value.strip()
    if value and not re.fullmatch(r"[1-9][0-9]{0,14}", value):
        raise ValueError("Nexus Mods ID must be a positive numeric ID, e.g. 39614 (or blank)")
    return value


def build(mod: str, version: str, output: Path, nexus_id: str = "") -> Path:
    version = normalize_version(version)
    nexus_id = normalize_nexus_id(nexus_id)

    descriptions = json.loads(Path(".github/mod-descriptions.json").read_text("utf-8"))
    if mod not in descriptions:
        raise ValueError(f"Unknown mod {mod!r}. Choose a listed mod.")
    metadata = descriptions[mod]
    name = metadata["name"]
    summary = metadata["summary"]
    if not all(isinstance(v, str) and v and "\n" not in v for v in (name, summary)):
        raise ValueError("Mod name and summary must be nonempty, single-line strings")

    is_sources = metadata.get("package_type") == "sources"
    is_local_audio = metadata.get("package_type") == "local_audio"
    files = tracked_source_files(mod) if is_sources or is_local_audio else tracked_install_files(mod)
    if not files:
        raise ValueError(f"No tracked installable files in {mod}/")
    required_files = metadata.get("required_files", [])
    if not isinstance(required_files, list) or not all(isinstance(p, str) for p in required_files):
        raise ValueError("Invalid required_files metadata")
    tracked = {PurePosixPath(*path.parts[1:]).as_posix(): path for path in files}
    for required in required_files:
        path = tracked.get(required)
        if path is None:
            raise ValueError(f"Required release file missing or untracked: {required}")
        if Path(str(path)).stat().st_size == 0:
            raise ValueError(f"Required release file is empty: {required}")
        if path.suffix.lower() == ".ogg":
            with Path(str(path)).open("rb") as src:
                if src.read(4) != b"OggS":
                    raise ValueError(f"Invalid OGG audio: {required}")
    output.mkdir(parents=True, exist_ok=True)
    zip_filename = mod.replace("_", "-") + "-" + version + ".zip"
    zip_path = output / zip_filename
    with ZipFile(zip_path, "w", compression=ZIP_DEFLATED, compresslevel=9) as archive:
        for path in files:
            installed_path = PurePosixPath(*path.parts[1:]).as_posix()
            info = ZipInfo(installed_path, date_time=(2020, 1, 1, 0, 0, 0))
            info.compress_type = ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            archive.writestr(info, Path(str(path)).read_bytes(), compress_type=ZIP_DEFLATED, compresslevel=9)

    with ZipFile(zip_path) as archive:
        if archive.testzip() is not None:
            raise ValueError("Release ZIP integrity check failed")
        if set(archive.namelist()) != set(tracked):
            raise ValueError("Release ZIP contents differ from tracked package files")

    digest = sha256(zip_path)
    release_tag = mod.lower().replace("_", "-") + "-" + version
    requirements = metadata.get("requires", [])
    if not isinstance(requirements, list) or any(req not in descriptions for req in requirements):
        raise ValueError("Invalid mod dependency metadata")
    required_line = (
        "**Requires:** " + ", ".join(descriptions[req]["name"] for req in requirements) + ".\n\n"
        if requirements else ""
    )
    install = (
        "**Type:** Translator source archive. Do NOT extract into the game directory.\n\n"
        if is_sources else
        "**Type:** Configuration-only package; audio is not included. Follow the included README to supply the track from your own game. See Nexus Mods for the mod listing.\n\n"
        if is_local_audio else
        "**Install:** Extract the ZIP into your Cyberpunk 2077 game directory. "
        "The archive contains game-ready folders only; no tools, docs, or saved settings.\n\n"
    )
    notes = (
        f"## {name} {version}\n\n"
        f"{summary}\n\n"
        f"{required_line}"
        + (f"**Nexus Mods:** https://www.nexusmods.com/cyberpunk2077/mods/{nexus_id}\n\n" if nexus_id else "")
        + "**Game:** Cyberpunk 2077 2.5\n\n"
        f"{install}"
        "### SHA-256\n\n"
        f"{chr(96)}{digest}  {zip_filename}{chr(96)}\n"
    )
    (output / "SHA256SUMS.txt").write_text(f"{digest}  {zip_filename}\n", encoding="utf-8")
    (output / "RELEASE_NOTES.md").write_text(notes, encoding="utf-8")
    (output / "RELEASE_TAG.txt").write_text(release_tag + "\n", encoding="utf-8")
    (output / "RELEASE_TITLE.txt").write_text(f"{name} {version}\n", encoding="utf-8")
    print(f"{name}: {len(files)} files -> {zip_path} ({digest})")
    print(f"Release tag: {release_tag}")
    return zip_path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mod", required=True, help="One mod directory, e.g. UndiscoverMe_Teleporter")
    parser.add_argument("--tag", required=True, help="Mod version, e.g. 1.0.0 or v1.0.0")
    parser.add_argument("--output", default="dist")
    parser.add_argument("--nexus-id", default="", help="Optional numeric Nexus Mods ID")
    args = parser.parse_args()
    try:
        build(args.mod, args.tag, Path(args.output), nexus_id=args.nexus_id)
    except (ValueError, FileNotFoundError) as err:
        parser.error(str(err))


if __name__ == "__main__":
    main()
