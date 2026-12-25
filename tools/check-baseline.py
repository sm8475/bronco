#!/usr/bin/env python3
"""Check sibling repositories, package sources and an optional kernel build."""

import argparse
import hashlib
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def setting(text, name):
    match = re.search(rf'\b{name}="?([^"\s]+)', text)
    require(match, f"Missing {name}")
    return match[1]


def verify(path, expected):
    with path.open("rb") as stream:
        actual = hashlib.file_digest(stream, "sha512").hexdigest()
    require(actual == expected, f"Bad checksum for {path.name}")


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--build", type=Path)
parser.add_argument("--distfiles", type=Path)
args = parser.parse_args()
bronco = Path(__file__).resolve().parents[1]
android = bronco.parent / "bronco-android"
manifest = ET.parse(android / "manifest/bronco.xml")
board = (android / "BoardConfig.mk").read_text()
packages = bronco / "pmos"
kernel = (packages / "linux-postmarketos-qcom-sm8475/APKBUILD").read_text()
release = setting(kernel, "pkgver") + setting(kernel, "LOCALVERSION")
require(setting(kernel, "LOCALVERSION") == setting(board, "LOCALVERSION"),
        "Kernel suffix mismatch")

for recipe in sorted(packages.glob("*/APKBUILD")):
    text = recipe.read_text()
    directory = recipe.parent
    sums = text.split('sha512sums="', 1)[1].split('"', 1)[0].split()
    require(sums and len(sums) % 2 == 0, f"Invalid checksums in {recipe}")
    files = dict(zip(sums[1::2], sums[::2]))
    if "_commit=" in text:
        name = setting(text, "url").split("/")[-1]
        revision = setting(text, "_commit")
        project = manifest.find(f"project[@name='sm8475/{name}']")
        require(project is not None and project.get("revision") == revision,
                f"{name} revision mismatch")
        head = subprocess.check_output(["git", "rev-parse", "HEAD"],
                                       cwd=bronco.parent / name, text=True).strip()
        require(head == revision, f"{name} HEAD differs from package")
        require(f"{name}-{revision}.tar.gz" in files, f"Stale {name} archive name")
        if not args.distfiles:
            continue
        directory = args.distfiles
    for filename, digest in files.items():
        verify(directory / filename, digest)

if args.build:
    out = args.build
    actual = (out / "include/config/kernel.release").read_text().strip()
    require(actual == release, f"Expected {release}, found {actual}")
    config = (out / ".config").read_text().splitlines()
    require("CONFIG_ANDROID_BINDER_IPC_RUST=y" in config, "Missing Rust Binder")
    modules = (out / "modules.order").read_text().splitlines()
    paths = [(out / m).with_suffix(".ko") for m in modules]
    built = {path.name for path in paths if path.is_file()}
    missing = set((android / "configs/modules.load").read_text().split()) - built
    require(not missing, f"Missing modules: {sorted(missing)}")

print(f"{release} matches Android and postmarketOS")
