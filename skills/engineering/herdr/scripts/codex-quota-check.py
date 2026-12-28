"""Check the default launch route using the Herdr agent launcher."""

from pathlib import Path
import runpy
import sys

sys.argv.insert(1, "check")
runpy.run_path(str(Path(__file__).resolve().with_name("launch-agent.py")), run_name="__main__")
