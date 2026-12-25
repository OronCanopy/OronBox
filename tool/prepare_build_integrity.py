#!/usr/bin/env python3
"""Prepare per-build Dart defines shared by Bash, PowerShell and release CI."""
import argparse
import hashlib
import hmac
import json
import os
from pathlib import Path
import re
import sys
import tempfile

ATTESTATION_NAMES = ("OB_AUTH_TAG", "OB_AUTH_COMMIT", "OB_RELEASE_KEY")
OPLUS_NAMES = (
    "OB_OPLUS_BUSINESS_APP_KEY",
    "OB_OPLUS_SDK_APP_KEY",
    "OB_OPLUS_SDK_TRANSPORT_KEY",
    "OB_OPLUS_HEALTH_SIGNING_KEY",
)


def read_json(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (ValueError, OSError):
        return None


def valid_oplus(value):
    return isinstance(value, dict) and all(
        isinstance(value.get(name), str) and value[name] for name in OPLUS_NAMES
    )


def valid_config(value, version, commit):
    return (
        isinstance(value, dict)
        and value.get("OB_AUTH_TAG") == version
        and value.get("OB_AUTH_COMMIT") == commit
        and isinstance(value.get("OB_RELEASE_KEY"), str)
        and re.fullmatch(r"[a-fA-F0-9]{64}", value["OB_RELEASE_KEY"])
    )


def write_config(path, config):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, name = tempfile.mkstemp(prefix=".integrity-", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as output:
            json.dump(config, output, indent=2)
            output.write("\n")
        os.chmod(name, 0o600)
        os.replace(name, path)
    finally:
        Path(name).unlink(missing_ok=True)


def attestation_config(paths, version, commit):
    master = os.environ.get("ORONBOX_AUTH_MASTER", "")
    release_key = os.environ.get("OB_RELEASE_KEY", "")
    if master or release_key:
        source = master or release_key
        if not re.fullmatch(r"[a-fA-F0-9]{64}", source):
            raise ValueError("Attestation key must contain exactly 64 hexadecimal characters")
        key = bytes.fromhex(source)
        if master:
            key = hmac.digest(key, f"oronbox:v1:{version}:{commit}".encode(), "sha256")
        return dict(OB_AUTH_TAG=version, OB_AUTH_COMMIT=commit, OB_RELEASE_KEY=key.hex())
    for path in paths:
        value = read_json(path)
        if valid_config(value, version, commit):
            return {name: value[name] for name in ATTESTATION_NAMES}
    return None


def oplus_config(paths):
    source = os.environ.get("ORONBOX_OPLUS_DEFINES", "")
    if source:
        try:
            value = json.loads(source)
        except ValueError:
            # The parser error would quote the secret.
            raise ValueError("ORONBOX_OPLUS_DEFINES is not valid JSON") from None
        if not valid_oplus(value):
            raise ValueError("ORONBOX_OPLUS_DEFINES must define " + ", ".join(OPLUS_NAMES))
        return {name: value[name] for name in OPLUS_NAMES}
    for path in paths:
        value = read_json(path)
        if valid_oplus(value):
            return {name: value[name] for name in OPLUS_NAMES}
    return None


def prepare(root, version, commit, require_keys=False):
    if not re.fullmatch(r"\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?", version):
        raise ValueError("Invalid build version")
    if not re.fullmatch(r"[0-9a-fA-F]{40}|[0-9a-fA-F]{64}", commit):
        raise ValueError("Expected the full Git commit")
    build = root / "build/integrity_defines.json"
    saved = root / "config/integrity_defines.local.json"
    attestation = attestation_config((build, saved), version, commit)
    oplus = oplus_config((root / "config/oplus_defines.local.json", build))
    missing = []
    if attestation is None:
        missing.append(
            "OronBox server key: set ORONBOX_AUTH_MASTER or OB_RELEASE_KEY, or provide "
            "config/integrity_defines.local.json matching this version and commit"
        )
    if oplus is None:
        missing.append(
            "OPlus keys: set ORONBOX_OPLUS_DEFINES or provide config/oplus_defines.local.json"
        )
    if missing and require_keys:
        raise ValueError("; ".join(missing))
    config = {**(attestation or {}), **(oplus or {})}
    if os.environ.get("GITHUB_ACTIONS") == "true":
        for name in ("OB_RELEASE_KEY", *OPLUS_NAMES):
            if name in config:
                print("::add-mask::" + config[name], flush=True)
    # Always replace the build file so stale keys never reach a new version.
    write_config(build, config)
    if attestation:
        write_config(saved, attestation)
    for item in missing:
        print("WARNING: building an UNOFFICIAL version without " + item, file=sys.stderr)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", required=True)
    parser.add_argument("--commit", required=True)
    parser.add_argument("--project-root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument(
        "--require-keys",
        action="store_true",
        help="Fail instead of producing an unofficial build when a key is missing",
    )
    args = parser.parse_args()
    try:
        prepare(args.project_root, args.version, args.commit, args.require_keys)
    except (ValueError, OSError) as error:
        parser.exit(1, f"Build key configuration failed: {error}\n")


if __name__ == "__main__":
    main()
