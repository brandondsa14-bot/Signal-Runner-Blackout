"""Build a native, compiler-free handoff ZIP on the computer that will target it."""
import argparse
import os
import platform
import shutil
import subprocess
import tempfile
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[1]


def main():
    system = platform.system()
    if system not in {"Darwin", "Linux"}:
        raise SystemExit("Use this builder on macOS or Linux.")
    platform_name = "macOS" if system == "Darwin" else "Linux"
    parser = argparse.ArgumentParser(description=__doc__)
    default = Path(f"Signal-Runner-{platform_name}-{platform.machine()}.zip")
    parser.add_argument("output", nargs="?", type=Path, default=default)
    output = parser.parse_args().output.expanduser().resolve()
    if output.exists():
        parser.error(f"The output already exists. Choose a fresh filename: {output}")
    odin = shutil.which(os.environ.get("ODIN", "odin"))
    if not odin:
        parser.error("Open the terminal where odin run src works and retry.")
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as temporary:
        staging = Path(temporary)
        binary = staging / "SignalRunner"
        subprocess.run([odin, "build", "src", "-o:speed", f"-out:{binary}"], cwd=ROOT, check=True)
        launcher = staging / ("Play.command" if system == "Darwin" else "play.sh")
        launcher.write_text('#!/bin/sh\nset -eu\ncd -- "$(dirname -- "$0")"\nexec ./SignalRunner\n')
        launcher.chmod(0o755)
        (staging / "telemetry").mkdir()
        prefix = "Signal-Runner-Blackout"
        artifact = staging / "handoff.zip"
        with ZipFile(artifact, "w", ZIP_DEFLATED, compresslevel=6) as zipped:
            for source in (binary, launcher, staging / "telemetry", ROOT / "ATTRIBUTION.md"):
                zipped.write(source, f"{prefix}/{source.name}")
            for folder in ("assets", "data"):
                for source in sorted((ROOT / folder).rglob("*")):
                    if source.name in {"ambience.mp3", "pickup.mp3", ".DS_Store"}:
                        continue  # Legacy, unused audio without confirmed distribution rights
                    if source.is_file():
                        zipped.write(source, f"{prefix}/{source.relative_to(ROOT).as_posix()}")
            start = "Double-click Play.command in Finder." if system == "Darwin" else "Run ./play.sh in this folder."
            zipped.write(ROOT / "docs" / "history" / "assets.csv", f"{prefix}/assets.csv")
            zipped.writestr(f"{prefix}/START-HERE.txt",
                            f"Signal Runner: Blackout\n\nExtract the whole folder. {start}\n"
                            "Select Story for slower pursuit. Guided is the default. Press Enter to start.\n"
                            "Move with arrows. E acts on the gold target. Q changes that target. N opens Notes and the current lead.\n")
        with ZipFile(artifact) as check:
            if check.testzip() is not None:
                raise SystemExit("The handoff archive could not be verified.")
        # Same-filesystem link publishes the finished archive without replacing an existing file.
        os.link(artifact, output)
    print(f"Created {output} for {platform_name} {platform.machine()}. Extract and open {launcher.name}.")


if __name__ == "__main__":
    main()
