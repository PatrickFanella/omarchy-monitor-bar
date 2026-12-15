# SPDX-License-Identifier: MIT
"""Run the whole bar on three headless outputs, away from the live desktop."""

import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent.parent
SHELL = Path("/usr/share/omarchy/shell")


@unittest.skipUnless(
    shutil.which("quickshell") and shutil.which("sway") and (SHELL / "Ui").is_dir(),
    "requires sway and the installed Omarchy Quickshell runtime",
)
class BarRuntimeTest(unittest.TestCase):
    def test_bar_on_three_outputs(self) -> None:
        with tempfile.TemporaryDirectory(prefix="monitor-bar-runtime-") as temporary:
            root = Path(temporary)
            shell = root / "shell"
            for path in (shell, root / "home/.config/omarchy", root / "run"):
                path.mkdir(parents=True)
            (root / "run").chmod(0o700)
            (root / "home/.config/omarchy/shell.json").write_text("{}", encoding="utf-8")
            for name in ("Commons", "Ui"):
                (shell / name).symlink_to(SHELL / name, target_is_directory=True)
            shutil.copyfile(ROOT / "tests/bar_runtime.qml", shell / "shell.qml")
            log = root / "shell.log"
            config = root / "sway.conf"
            config.write_text(
                f"exec sh -c 'timeout 30 quickshell --no-color -p {shell} >{log} 2>&1; swaymsg exit'\n",
                encoding="utf-8",
            )
            # A clean environment, so nothing reaches the running desktop.
            env = {
                "HOME": str(root / "home"),
                "XDG_RUNTIME_DIR": str(root / "run"),
                "PATH": "/usr/bin:/bin",
                "LANG": "C.UTF-8",
                "PLUGIN_DIR": str(ROOT),
                "OMARCHY_PATH": "/usr/share/omarchy",
                "WLR_BACKENDS": "headless",
                "WLR_HEADLESS_OUTPUTS": "3",
                "WLR_RENDERER": os.environ.get("WLR_RENDERER", "pixman"),
                "WLR_LIBINPUT_NO_DEVICES": "1",
                "QT_QUICK_BACKEND": "software",
                "STEP_MS": os.environ.get("STEP_MS", "700"),
            }
            subprocess.run(["sway", "-c", str(config)], env=env, capture_output=True, timeout=60, check=False)
            output = log.read_text(encoding="utf-8")
        result = re.search(r"BAR_RUNTIME (\[.*\])", output)
        self.assertIsNotNone(result, output)
        assert result is not None
        failed = [line for line in json.loads(result.group(1)) if not line.startswith("ok ")]
        self.assertEqual(failed, [], output)
        problems = [
            line for line in output.splitlines()
            if re.search(r"TypeError|ReferenceError|Binding loop|Unable to assign|is not defined", line)
        ]
        self.assertEqual(problems, [], output)


if __name__ == "__main__":
    unittest.main()
