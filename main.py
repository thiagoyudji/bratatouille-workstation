import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import shutil
import tempfile

ROOT = Path(__file__).resolve().parent
STATE = Path.home() / ".local/state/bratatouille-workstation"

def ensure_dependencies(name):
    requirements = {
        "018_audio_access.sh": {"xterm": "xterm", "alsamixer": "alsa-utils", "rsvg-convert": "librsvg2-bin"},
        "025_graphical_volume.sh": {"pavucontrol": "pavucontrol"},
    }
    packages = requirements.get(name)
    if not packages:
        return
    missing = [package for command, package in packages.items() if not shutil.which(command)]
    if missing:
        print("Instalando dependencias de " + name + ": " + ", ".join(missing), flush=True)
        subprocess.run(["sudo", "apt-get", "update"], check=True)
        subprocess.run(["sudo", "apt-get", "install", "-y", "--no-install-recommends", *missing], check=True)
    absent = [command for command in packages if not shutil.which(command)]
    if absent:
        raise SystemExit("Dependencias indisponiveis: " + ", ".join(absent))

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--fresh", action="store_true")
    p.add_argument("--update", action="store_true")
    p.add_argument("--status", action="store_true")
    p.add_argument("--dry-run", action="store_true")
    a = p.parse_args()
    if os.geteuid() == 0:
        p.error("Execute como usuario normal, sem sudo.")
    release = dict(line.split("=", 1) for line in Path("/etc/os-release").read_text().splitlines() if "=" in line)
    if release.get("ID") != "debian" or release.get("VERSION_ID", "").strip('"') != "13":
        p.error("Requer Debian 13")
    migrations = sorted((ROOT / "migrations").glob("*.sh"))
    ids = [m.name.split("_")[0] for m in migrations]
    if not migrations or any(not re.fullmatch(r"[0-9]{3}_[a-z0-9_]+\.sh", m.name) for m in migrations) or len(set(ids)) != len(ids):
        p.error("Invalid migration names")
    STATE.mkdir(parents=True, exist_ok=True, mode=0o700)
    with (STATE / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        journal = STATE / "journal.json"
        done = json.loads(journal.read_text()) if journal.exists() else {}
        hashes = {m.name: hashlib.sha256(m.read_bytes()).hexdigest() for m in migrations}
        for name, digest in done.items():
            if hashes.get(name) != digest:
                p.error("Migration modified or missing: " + name)
        for m in migrations:
            subprocess.run(["bash", "-n", str(m)], check=True)
        for m in migrations:
            print(("APPLIED " if m.name in done else "PENDING ") + m.name, flush=True)
        if a.status or a.dry_run:
            return
        if a.fresh and done:
            p.error("--fresh only on unregistered installation")
        env = dict(os.environ, BRATAS_MODE="fresh" if a.fresh else "update")
        for m in migrations:
            if m.name in done:
                continue
            print("Running " + m.name, flush=True)
            ensure_dependencies(m.name)
            subprocess.run(["bash", str(m)], cwd=ROOT, env=env, check=True)
            done[m.name] = hashes[m.name]
            with tempfile.NamedTemporaryFile(mode="w", dir=STATE, delete=False) as f:
                json.dump(done, f, indent=2)
                f.flush()
                os.fsync(f.fileno())
            os.replace(f.name, journal)
        print("All migrations applied.")

if __name__ == "__main__":
    main()
