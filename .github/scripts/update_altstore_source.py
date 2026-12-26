#!/usr/bin/env python3
"""Update AltStore source.json with a newly built Bloom release."""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Update AltStore source.json")
    parser.add_argument("--source", default="source.json", help="Path to source.json")
    parser.add_argument("--version", required=True, help="Marketing version (e.g. 1.0.1)")
    parser.add_argument("--build", required=True, help="Build number (e.g. 1)")
    parser.add_argument("--download-url", required=True, help="Direct download URL to Bloom.ipa")
    parser.add_argument("--size", required=True, type=int, help="IPA file size in bytes")
    parser.add_argument("--changelog", required=True, help="Release notes for this version")
    parser.add_argument("--min-os", default="18.0", help="Minimum iOS version")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    source_path = Path(args.source)
    data = json.loads(source_path.read_text(encoding="utf-8"))

    apps = data.get("apps", [])
    if not apps:
        raise SystemExit("source.json does not contain any app entries.")

    app = apps[0]
    versions = app.get("versions", [])

    # Remove any duplicate entry with the same version string
    versions = [entry for entry in versions if entry.get("version") != args.version]

    new_entry = {
        "version": args.version,
        "buildVersion": str(args.build),
        "date": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "localizedDescription": args.changelog.strip() or f"Bloom {args.version}",
        "downloadURL": args.download_url,
        "size": args.size,
        "minOSVersion": args.min_os,
    }

    # Prepend newest version first (AltStore requirement)
    versions.insert(0, new_entry)
    app["versions"] = versions

    source_path.write_text(
        json.dumps(data, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"Updated {source_path} with Bloom v{args.version} ({args.size} bytes)")


if __name__ == "__main__":
    main()
