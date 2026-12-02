"""Validate Progression Shards manifests and release ZIP without game assets."""
import argparse
import hashlib
import json
import re
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / "Progression_Shards"
ID = "m1nsook.progression-shards"
BASE = f"red4ext/plugins/m1arc/mods/{ID}"
SCRIPT = "r6/scripts/progressionshards/ProgressionShards.reds"
EXPECTED = {
    "spawn_perk_point": "Items.PerkPointSkillbook",
    "spawn_cyberware_capacity": "Items.CWCapacityPermaReward_Legendary",
    "spawn_carry_capacity": "Items.AirdropPermaReward",
    "spawn_solo_xp": "Items.BodySkillbook_Strong",
    "spawn_headhunter_xp": "Items.CoolSkillbook_Strong",
    "spawn_netrunner_xp": "Items.IntelligenceSkillbook_Strong",
    "spawn_shinobi_xp": "Items.ReflexSkillbook_Strong",
    "spawn_engineer_xp": "Items.TechnicalSkillbook_Strong",
}
FILES = {SCRIPT, *(f"{BASE}/{name}" for name in (
    "mod.json", "settings.json", "language/pl_PL.json", "language/ko_KR.json"
))}


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def validate():
    manifest = load(MOD / BASE / "mod.json")
    assert manifest["id"] == ID
    assert manifest["format"] == 1
    assert manifest["version"] == "1.0.0"
    assert manifest["requires"]["m1arc"] == "1.1.1"
    assert manifest["scope"] == "Cheats"
    settings = load(MOD / BASE / "settings.json")
    ids = [setting["id"] for setting in settings]
    assert len(ids) == len(set(ids)) and set(ids) == set(EXPECTED)
    for setting in settings:
        assert setting["kind"] == "action"
        for field in ("label", "buttonLabel", "group", "description"):
            assert isinstance(setting[field], str) and setting[field].strip()
    for locale in ("pl_PL", "ko_KR"):
        language = load(MOD / BASE / "language" / f"{locale}.json")
        for field in ("name", "shortDesc", "description"):
            assert isinstance(language[field], str) and language[field].strip()
        assert set(language["settings"]) == set(EXPECTED)
        for setting in language["settings"].values():
            for field in ("label", "buttonLabel", "group", "description"):
                assert isinstance(setting[field], str) and setting[field].strip()
    source = (MOD / SCRIPT).read_text(encoding="utf-8")
    actions = re.findall(r'HandleAction\("([^"]+)",\s*t"([^"]+)"', source)
    assert len(actions) == len(EXPECTED) and dict(actions) == EXPECTED
    assert f'M1Arc_ConsumeAction("{ID}", actionId)' in source
    metadata = load(ROOT / ".github/mod-descriptions.json")["Progression_Shards"]
    catalog = [m for m in load(ROOT / ".github/mod-catalog.json") if m["path"] == "Progression_Shards"]
    assert len(catalog) == 1 and catalog[0]["nexus_id"] == 40382
    assert catalog[0]["name"] == metadata["name"] == manifest["name"]
    assert set(metadata["required_files"]) == FILES
    release = (ROOT / ".github/workflows/release.yml").read_text(encoding="utf-8")
    assert re.search(r"(?m)^\s+- Progression_Shards\s*$", release)
    print("PASS: manifests, translations, action IDs, item mapping and release metadata")


def validate_zip(dist):
    archives = list(dist.glob("*.zip"))
    assert len(archives) == 1, archives
    archive = archives[0]
    with ZipFile(archive) as z:
        assert z.testzip() is None
        assert len(z.namelist()) == len(FILES) and set(z.namelist()) == FILES
        for path in FILES:
            assert z.read(path) == (MOD / path).read_bytes()
    assert (dist / "RELEASE_TAG.txt").read_text().strip() == "progression-shards-v1.0.0"
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    assert (dist / "SHA256SUMS.txt").read_text().strip() == f"{digest}  {archive.name}"
    print("PASS: exact game-root ZIP contents, release tag and checksum")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dist", type=Path)
    args = parser.parse_args()
    validate()
    if args.dist:
        validate_zip(args.dist)
