"""Gate ShellCheck errors; allow only exact frozen legacy findings."""
import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEGACY = {
    "upgrade-v4.sh": ("88fa2116c79c26c2ed53dbdbd85fe9c9062712d1", 47),
    "modules/03-desktop.sh": ("03db27547271b0d8451e35ac5b993750dcadc305", 23),
    "migrations/004_visual_polish.sh": ("f5d20e1cafbaa1d31a5e81d9b28d709f09159d34", 25),
}

def allowed(path, finding):
    entry = LEGACY.get(path)
    if not entry or finding["code"] != 1087 or finding["line"] != entry[1]:
        return False
    data = (ROOT / path).read_bytes()
    digest = hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest()
    return digest == entry[0]

def main():
    failed = False
    for p in sorted(ROOT.rglob("*.sh")):
        if ".git" in p.parts:
            continue
        path = p.relative_to(ROOT).as_posix()
        result = subprocess.run(["shellcheck", "--severity=error", "--format=json", path],
                                cwd=ROOT, capture_output=True, text=True)
        if result.returncode not in (0, 1):
            print(result.stderr or result.stdout)
            return 1
        findings = json.loads(result.stdout)
        if result.returncode == 1 and not findings:
            return 1
        for finding in findings:
            exempt = allowed(path, finding)
            print(f"{'LEGACY' if exempt else 'ERROR'} {path}:{finding['line']} SC{finding['code']}: {finding['message']}")
            failed |= not exempt
    return int(failed)

if __name__ == "__main__":
    raise SystemExit(main())
