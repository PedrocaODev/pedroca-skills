"""Run the shared Herdr launcher from an installed skill or the checkout."""

from pathlib import Path
import runpy


def main():
    skill = Path(__file__).resolve().parents[1]
    for herdr in (skill.parent / "herdr", skill.parent.parent / "engineering/herdr"):
        launcher = herdr / "scripts/launch-agent.py"
        if launcher.is_file():
            runpy.run_path(str(launcher), run_name="__main__")
            return
    raise SystemExit("Cannot find the Herdr launcher. Install the herdr skill alongside herdr-orchestration.")


if __name__ == "__main__":
    main()
