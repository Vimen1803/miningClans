"""Build a distributable source archive and check every file against the workspace."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import hashlib
root=Path(__file__).resolve().parents[1]
files=[root/name for name in ('MiningClans_Actual.rbxl','README.md','default.project.json','.gitignore')]
for folder in ('src','world','tests','tools','docs','assets'):
    files.extend(f for f in (root/folder).rglob('*') if f.is_file() and '__pycache__' not in f.parts)
path=root/'MiningClans_Entrega.zip'
with ZipFile(path,'w',ZIP_DEFLATED) as z:
    for f in sorted(files):
        z.write(f,f.relative_to(root).as_posix())
with ZipFile(path) as z:
    assert z.testzip() is None
    assert len(z.namelist())==len(files)
    for f in files:
        assert z.read(f.relative_to(root).as_posix())==f.read_bytes()
print('PASS',len(files),'files',path.name,path.stat().st_size,'bytes')
print('SHA256',hashlib.sha256(path.read_bytes()).hexdigest())

