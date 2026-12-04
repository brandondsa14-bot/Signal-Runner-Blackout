"""Preview or apply this release to an existing checkout, preserving local work."""
import argparse
import base64
import hashlib
import json
import os
import shutil
import subprocess
import tempfile
import zlib
from pathlib import Path

SOURCE=Path(__file__).resolve().parents[1]
MANIFEST='tools/merge_manifest.json'

def digest(data):
    return hashlib.sha256(data).hexdigest()

def safe_path(root,name):
    relative=Path(name)
    if relative.is_absolute() or '..' in relative.parts:
        raise ValueError(f'Unexpected path in release manifest: {name}')
    path=root/relative
    at=root
    for part in relative.parts:
        at=at/part
        if at.is_symlink():
            raise ValueError(f'Please review this symbolic link manually: {at}')
    return path

def merge_text(old, base, new):
    if base == new:
        return old
    if not shutil.which('git') or any(b'\0' in data for data in (old, base, new)):
        return None
    with tempfile.TemporaryDirectory() as tmp:
        local, ancestor, release = [Path(tmp) / label for label in ('local','ancestor','release')]
        for path,data in ((local,old),(ancestor,base),(release,new)):
            path.write_bytes(data)
        result = subprocess.run(['git','merge-file','-p',str(local),str(ancestor),str(release)],
                                capture_output=True)
        return result.stdout if result.returncode == 0 else None

def plan(dest, recipe):
    actions, conflicts = [], []
    local_manifest = safe_path(dest,MANIFEST)
    marker = digest(local_manifest.read_bytes()) if local_manifest.is_file() else None
    current_marker = digest((SOURCE / MANIFEST).read_bytes())
    installed = marker == current_marker
    # Some users copied the earlier demo into their checkout without its tools.
    demo = marker == recipe['demo_manifest'] or all(
        safe_path(dest,name).is_file() for name in ('src/case_story.odin','src/case_leads.odin'))
    resonance = marker == recipe['resonance_manifest'] or (
        safe_path(dest,'src/carrier_lock.odin').is_file() and safe_path(dest,'data/levels/bathroom.json').is_file())
    dispatch = marker == recipe['dispatch_manifest'] or all(
        safe_path(dest,name).is_file() for name in ('src/dispatch_guidance.odin','src/field_atmosphere.odin'))
    counterphase = marker == recipe['counterphase_manifest'] or all(
        safe_path(dest,name).is_file() for name in ('src/c17_link.odin','src/field_stations.odin'))
    last = marker == recipe['last_manifest'] or (
        marker is None and safe_path(dest,'src/field_radio.odin').is_file())
    call = marker == recipe['call_manifest'] or (marker is None and safe_path(dest,'src/last_call.odin').is_file())
    five = marker == recipe['five_manifest'] or (marker is None and safe_path(dest,'src/mirror_waves.odin').is_file())
    edition = 'five' if five else 'call' if call else 'last' if last else 'counterphase' if counterphase else 'dispatch' if dispatch else 'resonance' if resonance else 'demo' if demo else 'original'
    entries = [e for e in recipe['files'] if not e['path'].startswith('telemetry/')]
    entries.append({'path':MANIFEST, 'after':current_marker, 'original':None, 'demo':recipe['demo_manifest'], 'resonance':recipe['resonance_manifest'], 'dispatch':recipe['dispatch_manifest'], 'counterphase':recipe['counterphase_manifest'], 'last':recipe['last_manifest'], 'call':recipe['call_manifest'], 'five':recipe['five_manifest']})
    for entry in entries:
        name = entry['path']
        new = safe_path(SOURCE,name).read_bytes()
        if digest(new) != entry['after']:
            raise ValueError(f'The extracted release has been edited: {name}')
        if installed:
            # This exact release was already applied. Later local edits belong to the user.
            continue
        target = safe_path(dest,name)
        if target.exists() and not target.is_file():
            conflicts.append(name+' (not a regular file)')
            continue
        old = target.read_bytes() if target.exists() else None
        if old == new:
            continue
        before = entry[edition]
        if before == entry['after']:
            continue
        if old is None:
            if before is None:
                actions.append((name,None,new,'add'))
            else:
                conflicts.append(name+' (the existing edition has a local deletion)')
            continue
        if digest(old) == before:
            actions.append((name,old,new,'update'))
            continue
        payload = recipe['text_bases'].get(before)
        if not payload:
            conflicts.append(name+' (local file differs; compare it in VS Code)')
            continue
        base = zlib.decompress(base64.b64decode(payload))
        if digest(base) != before:
            raise ValueError(f'Invalid common ancestor: {name}')
        merged = merge_text(old,base,new)
        if merged is None:
            conflicts.append(name+' (overlapping edits or Git unavailable)')
        elif merged != old:
            actions.append((name,old,merged,'combine'))
    return actions,conflicts

def replace_bytes(path,data,mode):
    path.parent.mkdir(parents=True,exist_ok=True)
    temporary=None
    try:
        with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as handle:
            temporary=Path(handle.name)
            handle.write(data)
        temporary.chmod(mode)
        os.replace(temporary,path)
    finally:
        if temporary and temporary.exists():temporary.unlink()

def apply(dest,actions):
    backup=Path(tempfile.mkdtemp(prefix='Signal-Runner-before-update-',dir=dest.parent))
    for name,old,_,_ in actions:
        if old is not None:
            copy=backup/name
            copy.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(dest/name,copy)
            if copy.read_bytes()!=old:
                raise SystemExit(f'Checkout changed during preview. Retry. Backups: {backup}')
    written=[]
    try:
        for name,old,new,_ in actions:
            path=safe_path(dest,name)
            if (path.read_bytes() if path.exists() else None)!=old:
                raise ValueError(f'Concurrent change to {name}. Run the preview again.')
            mode=(path if old is not None else SOURCE/name).stat().st_mode & 0o777
            if old is None and name in ('Play-on-Mac.command','play-linux.sh','playable/linux-x86_64/Signal-Runner-Blackout'):
                mode |= 0o111
            replace_bytes(path,new,mode)
            written.append((path,old,new,mode))
    except BaseException:
        for path,old,new,mode in reversed(written):
            if path.is_file() and path.read_bytes()==new:
                if old is None:path.unlink()
                else:replace_bytes(path,old,mode)
        print(f'Interrupted. Original files are in {backup}.')
        raise
    print(f'Updated {len(written)} files. Original versions are in {backup}.')

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('checkout',type=Path)
    parser.add_argument('--apply',action='store_true',help='write the previewed changes')
    args=parser.parse_args()
    dest=args.checkout.expanduser().resolve()
    if dest==SOURCE or SOURCE in dest.parents or dest in SOURCE.parents:
        parser.error('Extract the release beside your existing project, then specify that checkout.')
    if not (dest/'src/main.odin').is_file() or not (dest/'data/levels/security.json').is_file():
        parser.error('Choose the existing Signal-Runner-Blackout project root.')
    manifest=json.loads((SOURCE/MANIFEST).read_text())
    actions,conflicts=plan(dest,manifest)
    for name,_,_,kind in actions: print(f'{kind:8} {name}')
    if conflicts:
        for name in conflicts:print('CONFLICT '+name)
        raise SystemExit('Checkout untouched. Compare the listed conflicts in VS Code.')
    if not actions:
        print('This checkout already contains the release.')
    elif args.apply:
        apply(dest,actions)
    else:
        print(f'Preview: {len(actions)} files. Re-run with --apply to write them.')
if __name__=='__main__':
    main()
