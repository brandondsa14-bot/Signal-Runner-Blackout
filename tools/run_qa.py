"""Build a disposable input-playback executable using the exact release package."""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
root=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='signal-runner-qa-') as tmp:
    work=Path(tmp)
    shutil.copytree(root/'src',work/'src')
    main=work/'src/main.odin'
    main.write_text(main.read_text().replace('main :: proc()', 'normal_game_main :: proc()',1))
    shutil.copyfile(root/'tests/playback.odin.in',work/'src/playback.odin')
    for name in ('data','assets'):
        (work/name).symlink_to(root/name,target_is_directory=True)
    (work/'telemetry').mkdir()
    exe=work/'verify'
    subprocess.run([os.environ.get('ODIN','odin'),'build','src','-out:'+str(exe)],cwd=work,check=True)
    result=subprocess.run([str(exe)],cwd=work)
    if len(sys.argv)==3 and sys.argv[1]=="--frames":
        dest=Path(sys.argv[2]).resolve()
        dest.mkdir(parents=True,exist_ok=True)
        for image in work.glob("*.png"):
            shutil.copy2(image,dest/image.name)
    result.check_returncode()
