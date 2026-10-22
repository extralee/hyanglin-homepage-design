#!/usr/bin/env python3
"""Retire the unsafe root cron entry after checking Docker log limits (#109).

Run as root. Defaults to inspection; pass --apply to back up and update crontab.
"""
import argparse
import datetime
import json
import os
import pathlib
import subprocess


def run(*args):
    return subprocess.check_output(args, text=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    if os.geteuid() != 0:
        raise SystemExit("Run as root.")
    ids = run("docker", "ps", "-aq").split()
    if not ids:
        raise SystemExit("No containers found; refusing to change crontab.")
    containers = json.loads(run("docker", "inspect", *ids))
    expected = {"max-size": "10m", "max-file": "3"}
    for container in containers:
        config = container["HostConfig"]["LogConfig"]
        if config["Type"] != "json-file" or any(
            config.get("Config", {}).get(key) != value
            for key, value in expected.items()
        ):
            raise SystemExit(f"Log limits not verified: {container['Name']}")
    original = run("crontab", "-l")
    target = "30 3 * * * sh -c 'truncate -s 0 /var/lib/docker/containers/*/*-json.log' > /dev/null 2>&1"
    lines = original.splitlines(keepends=True)
    matches = [line for line in lines if line.strip() == target]
    if not matches:
        raise SystemExit("Target entry absent; no changes made.")
    if len(matches) != 1:
        raise SystemExit("Unexpected duplicate entries; no changes made.")
    updated = "".join(line for line in lines if line.strip() != target)
    print(f"Verified log limits on {len(containers)} containers; one cron entry matched.")
    if not args.apply:
        print("Inspection only. Use --apply to back up and remove the entry.")
        return
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    backup = pathlib.Path(f"/root/crontab-before-docker-log-fix-{stamp}")
    with open(backup, "x", opener=lambda path, flags: os.open(path, flags, 0o600)) as stream:
        stream.write(original)
    if run("crontab", "-l") != original:
        raise SystemExit("Crontab changed during inspection; refusing to overwrite.")
    subprocess.run(["crontab", "-"], input=updated, text=True, check=True)
    if run("crontab", "-l") != updated:
        raise SystemExit(f"Verification failed. Backup: {backup}")
    print(f"Removed only the truncate entry. Backup: {backup}")


if __name__ == "__main__":
    main()
