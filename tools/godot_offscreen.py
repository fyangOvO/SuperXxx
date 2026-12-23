# -*- coding: utf-8 -*-
"""Launch a Godot probe window off-screen (Win32 pinned), wait for it to exit.

用法：python tools/godot_offscreen.py <probe.tscn> [--size 1600x900] [--extra-arg ...]
窗口全程钉在 (-3000,-3000) 且不抢焦点；不在桌面留下可见窗口；退出后不留进程。
"""
from __future__ import annotations

import ctypes
import ctypes.wintypes as wt
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT = Path(r"C:\Users\11265\AppData\Local\Microsoft\WinGet\Packages"
              r"\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe"
              r"\Godot_v4.7.2-stable_win64.exe")
SWP_NOZORDER = 0x0004
SWP_NOACTIVATE = 0x0010
SWP_SHOWWINDOW = 0x0040
SW_SHOWNOACTIVATE = 4
SW_RESTORE = 9
user32 = ctypes.windll.user32

EnumWindowsProc = ctypes.WINFUNCTYPE(wt.BOOL, wt.HWND, wt.LPARAM)


def _pid_of(hwnd: int) -> int:
    pid = wt.DWORD()
    user32.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
    return pid.value


def pin_windows(pid: int, x: int = -3200, y: int = -3200) -> int:
    count = 0

    def cb(hwnd, _lparam):
        nonlocal count
        if _pid_of(hwnd) == pid and user32.IsWindowVisible(hwnd):
            if user32.IsIconic(hwnd):
                user32.ShowWindow(hwnd, SW_RESTORE)
            else:
                user32.ShowWindow(hwnd, SW_SHOWNOACTIVATE)
            user32.SetWindowPos(hwnd, 0, x, y, 0, 0,
                                SWP_NOZORDER | SWP_NOACTIVATE | SWP_SHOWWINDOW)
            count += 1
        return True

    user32.EnumWindows(EnumWindowsProc(cb), 0)
    return count


def main() -> int:
    args = sys.argv[1:]
    probe = args[0]
    extra = args[1:]
    size = None
    if "--size" in extra:
        i = extra.index("--size")
        size = extra[i + 1]
        del extra[i:i + 2]
    cmd = [str(GODOT), "--path", str(ROOT), probe, "--position", "-3200,-3200"]
    if size:
        cmd += ["--resolution", size]
    cmd += extra
    proc = subprocess.Popen(cmd, cwd=str(ROOT), stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace")
    deadline = time.time() + 90
    while proc.poll() is None and time.time() < deadline:
        pin_windows(proc.pid)
        time.sleep(0.03)
    if proc.poll() is None:
        proc.kill()
    out = proc.stdout.read() if proc.stdout else ""
    print(out)
    return proc.returncode or 0


if __name__ == "__main__":
    raise SystemExit(main())
