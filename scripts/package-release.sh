#!/usr/bin/env bash
set -euo pipefail

output="$(realpath -m -- "${1:?Usage: scripts/package-release.sh OUTPUT_DIRECTORY}")"
cd -- "$(dirname -- "$0")/.."
if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
  printf '%s\n' 'Commit source changes before packaging a release.' >&2
  exit 1
fi
if [[ "$(uname -sm)" != 'Linux x86_64' ]]; then
  printf '%s\n' 'This package targets Linux x86_64.' >&2
  exit 1
fi

revision="$(git rev-parse HEAD)"
version="$(awk '/^version: / { print $2 }' manifest.yml)"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
target="$(realpath -m -- "${CARGO_TARGET_DIR:-target}")"
cargo build --release --locked --target-dir "$target" --bin m5-project-status-provider

bundle="project-status-$version-linux-x86_64.tar.gz"
temp="$(mktemp -d)"
trap 'rm -rf -- "$temp"' EXIT
package="$temp/project-status"
mkdir -- "$package"
install -m 755 "$target/release/m5-project-status-provider" "$package/project-status-provider"
install -m 644 manifest.yml descriptor.bin LICENSE NOTICE "$package/"
mkdir -- "$output"
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner \
  --use-compress-program='gzip -n' -C "$package" -cf "$output/$bundle" .
install -m 644 manifest.yml descriptor.bin "$output/"
python3 - "$output" "$version" "$revision" "$bundle" <<'PY'
from pathlib import Path
import hashlib
import json
import sys

output = Path(sys.argv[1])
version, revision, bundle = sys.argv[2:]

def digest(name):
    with (output / name).open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

manifest = {
    "name": "project-status",
    "version": version,
    "kind": "greenfield-extension",
    "description": "Publish an operator-managed project status label through Spitzli Cloud.",
    "sourceRepo": "https://github.com/cloud-plugin/project-status",
    "revision": revision,
    "catalogOnly": True,
    "icon": "assets/icon.svg",
    "readme": "README.md",
    "runtimeManifestSha256": digest("manifest.yml"),
    "descriptorSha256": digest("descriptor.bin"),
}
(output / "tabularium.json").write_text(json.dumps(manifest, indent=2) + "\n")
assets = [bundle, "manifest.yml", "descriptor.bin", "tabularium.json"]
(output / "SHA256SUMS").write_text("".join(f"{digest(name)}  {name}\n" for name in assets))
PY
