import json
import re
import sys
from pathlib import Path

release = json.load(sys.stdin)
tag = release["tag_name"]
if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag) or release["draft"] or release["prerelease"]:
    sys.exit("Expected a stable release")
path = Path("Formula/skillc.rb")
formula = path.read_text()
old = re.search(r'  version "([0-9.]+)"', formula)[1]
version = tag[1:]
if tuple(map(int, version.split("."))) < tuple(map(int, old.split("."))):
    sys.exit("Refusing downgrade")
assets = {a["name"]: a["digest"] for a in release["assets"]}
checksums = {name: digest for digest, name in
             (line.split() for line in Path("checksums.txt").read_text().splitlines())}
updated = formula.replace(f'version "{old}"', f'version "{version}"')
for os in ("darwin", "linux"):
    for arch in ("arm64", "x64"):
        name = f"skillc-{os}-{arch}"
        digest = checksums[name]
        if not re.fullmatch("[a-f0-9]{64}", digest) or assets[name] != "sha256:" + digest:
            sys.exit(f"Invalid digest for {name}")
        updated, count = re.subn(r'(/' + name + r'".*\n +sha256 ")[a-f0-9]{64}', r'\g<1>' + digest, updated)
        if count != 1:
            sys.exit(f"Missing or duplicated URL for {name}")
if version == old and formula != updated:
    sys.exit("Existing release changed, review manually")
path.write_text(updated)
