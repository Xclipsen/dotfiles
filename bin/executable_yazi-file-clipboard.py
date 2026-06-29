#!/usr/bin/env python3

# pyright: reportMissingImports=false

import atexit
import os
import signal
import sys

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")

from gi.repository import Gdk  # type: ignore[attr-defined]
from gi.repository import Gio  # type: ignore[attr-defined]
from gi.repository import GLib  # type: ignore[attr-defined]
from gi.repository import Gtk  # type: ignore[attr-defined]

PID_FILE = "/tmp/yazi-file-clipboard.pid"
TIMEOUT_SECONDS = 300


def _cleanup_pid_file() -> None:
    try:
        with open(PID_FILE, "r", encoding="utf-8") as handle:
            if handle.read().strip() != str(os.getpid()):
                return
    except FileNotFoundError:
        return
    except OSError:
        return

    try:
        os.remove(PID_FILE)
    except FileNotFoundError:
        pass


def _kill_previous_owner() -> None:
    try:
        with open(PID_FILE, "r", encoding="utf-8") as handle:
            old_pid = int(handle.read().strip())
    except (FileNotFoundError, ValueError, OSError):
        return

    if old_pid == os.getpid():
        return

    try:
        os.kill(old_pid, signal.SIGTERM)
    except ProcessLookupError:
        return
    except OSError:
        return


def _write_pid_file() -> None:
    with open(PID_FILE, "w", encoding="utf-8") as handle:
        handle.write(str(os.getpid()))


def _collect_files(paths: list[str]) -> list[object]:
    files = []
    seen = set()
    for path in paths:
        absolute = os.path.abspath(path)
        if absolute in seen:
            continue
        if os.path.isfile(absolute):
            seen.add(absolute)
            files.append(Gio.File.new_for_path(absolute))
    return files


def main() -> int:
    if len(sys.argv) < 2:
        return 1

    _kill_previous_owner()
    _write_pid_file()
    atexit.register(_cleanup_pid_file)

    files = _collect_files(sys.argv[1:])
    if not files:
        return 1

    Gtk.init()
    display = Gdk.Display.get_default()
    if display is None:
        return 1

    clipboard = display.get_clipboard()
    provider = Gdk.ContentProvider.new_for_value(Gdk.FileList.new_from_list(files))
    if not clipboard.set_content(provider):
        return 1

    loop = GLib.MainLoop()
    deadline = GLib.get_monotonic_time() + TIMEOUT_SECONDS * 1_000_000

    def stop_if_done() -> bool:
        if not clipboard.is_local():
            loop.quit()
            return False
        if GLib.get_monotonic_time() >= deadline:
            loop.quit()
            return False
        return True

    for sig in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP):
        GLib.unix_signal_add(
            GLib.PRIORITY_DEFAULT, sig, lambda: (loop.quit(), False)[1]
        )

    GLib.timeout_add_seconds(1, stop_if_done)
    loop.run()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
