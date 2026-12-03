"""Capture each Flutter route from an existing Android device."""

import argparse
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import time


ROOT = Path(__file__).resolve().parents[1]
APP = "com.catuss.catuss_social"
TALL_ROUTES = {
    "profileExpanded": 1039,
    "signup": 955,
    "signupEmail": 994,
    "signupFilled": 1106,
    "verification": 955,
    "verificationFilled": 955,
}


def main():
    default_sdk = Path(os.environ.get("LOCALAPPDATA", ".")) / "Android" / "Sdk"
    default_adb = Path(os.environ.get("ANDROID_HOME", default_sdk)) / "platform-tools" / "adb.exe"
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--device", default="emulator-5554")
    parser.add_argument("--adb", default=shutil.which("adb") or str(default_adb))
    parser.add_argument("--settle", type=float, default=1.2, help="Seconds after the app window draws")
    parser.add_argument("--route", action="append", help="Capture only the given route name, repeatable")
    args = parser.parse_args()

    def adb(*parts):
        return subprocess.check_output([args.adb, "-s", args.device, *parts], timeout=45)

    catalog = (ROOT / "lib/src/catalog.dart").read_text(encoding="utf-8")
    routes = re.findall(r"^  (\w+)\('\d+:\d+', '[^']+'\)[,;]$", catalog, re.MULTILINE)
    if not routes or set(args.route or []) - set(routes):
        parser.error("Check the route names in lib/src/catalog.dart")
    output = ROOT / "docs/screenshots"
    output.mkdir(parents=True, exist_ok=True)
    if b"package:" not in adb("shell", "pm", "path", APP):
        parser.error("Install the Catuss APK on the selected device first")

    def override(prop):
        previous = adb("shell", "wm", prop).decode()
        match = re.search(r"Override \w+: (\S+)", previous)
        return match[1] if match else "reset"

    size, density = override("size"), override("density")
    ime_setting = "show_ime_with_hard_keyboard"
    original_ime = adb("shell", "settings", "get", "secure", ime_setting).decode().strip()
    try:
        adb("shell", "settings", "put", "secure", ime_setting, "1")
        adb("shell", "wm", "density", "320")
        last_height = None
        for index, route in enumerate(routes, start=1):
            if args.route and route not in args.route:
                continue
            height = TALL_ROUTES.get(route, 844)
            if height != last_height:
                adb("shell", "wm", "size", f"780x{height * 2}")
                last_height = height
            adb("shell", "am", "start", "-W", "-S", "-n", f"{APP}/.MainActivity",
                "--es", "route", f"/{route}")
            activity = f"{APP}/.MainActivity".encode()
            deadline = time.monotonic() + 15
            while time.monotonic() < deadline:
                activities = adb("shell", "dumpsys", "activity", "activities")
                if any(activity in line and b"ResumedActivity" in line
                       for line in activities.splitlines()):
                    break
                time.sleep(.3)
            else:
                raise RuntimeError(f"Catuss did not reach the foreground on {route}")
            time.sleep(args.settle)
            for attempt in range(10):
                screenshot = adb("exec-out", "screencap", "-p")
                if len(screenshot) > 16000:
                    break
                time.sleep(.5)
            else:
                raise RuntimeError(f"Flutter did not draw {route}")
            if not screenshot.startswith(b"\x89PNG\r\n\x1a\n"):
                raise RuntimeError(f"Invalid screenshot for {route}")
            if struct.unpack(">II", screenshot[16:24]) != (780, height * 2):
                raise RuntimeError(f"Unexpected screenshot size for {route}")
            name = re.sub(r"([A-Z])", r"-\1", route).lower()
            path = output / f"{index:02}-{name}.png"
            path.write_bytes(screenshot)
            print(path.name, flush=True)
    finally:
        adb("shell", "wm", "size", size)
        adb("shell", "wm", "density", density)
        if original_ime == "null":
            adb("shell", "settings", "delete", "secure", ime_setting)
        else:
            adb("shell", "settings", "put", "secure", ime_setting, original_ime)


if __name__ == "__main__":
    main()
