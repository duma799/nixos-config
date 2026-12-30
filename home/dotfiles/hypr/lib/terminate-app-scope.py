import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time


def terminate_scope(cgroup, pid, address):
    user = os.getuid()
    parent = f"/user.slice/user-{user}.slice/user@{user}.service/app.slice/"
    if not cgroup.startswith(parent):
        return
    unit = cgroup.removeprefix(parent)
    if not re.fullmatch(r"app-[a-zA-Z0-9_@.\\-]+\.scope", unit):
        return
    if any(name in unit.lower() for name in ("quickshell", "hyprpolkit", "xdg", "portal")):
        return

    scope = Path("/sys/fs/cgroup" + cgroup)
    inode = scope.stat().st_ino
    time.sleep(3)
    windows = json.loads(subprocess.check_output(["hyprctl", "-j", "clients"], timeout=2))
    for window in windows:
        if not window["mapped"]:
            continue
        if window["address"] == address and window["pid"] == pid:
            continue
        try:
            membership = Path(f"/proc/{window['pid']}/cgroup").read_text().strip()
        except FileNotFoundError:
            continue
        if window["pid"] == pid or membership == f"0::{cgroup}" or membership.startswith(f"0::{cgroup}/"):
            return

    if scope.stat().st_ino == inode:
        subprocess.run(
            ["systemctl", "--user", "kill", "--signal=SIGTERM", "--kill-whom=all", unit],
            timeout=2,
        )


if __name__ == "__main__":
    try:
        scope, pid, address = sys.argv[1:]
        terminate_scope(scope, int(pid), address)
    except FileNotFoundError:
        pass
