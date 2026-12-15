"""Package dist without an enclosing directory and optionally compare local HTTP."""
from hashlib import sha256
from pathlib import Path
import sys
from urllib.request import urlopen
from zipfile import ZIP_DEFLATED,ZipFile

root=Path(__file__).resolve().parents[2]
site=root/'dist'
archive=root/'ossuary-line-pages.zip'
files={f.relative_to(site).as_posix():f for f in sorted(site.rglob('*')) if f.is_file()}
assert 'index.html' in files and '_headers' in files
assert all(0<f.stat().st_size<25000000 for f in files.values())
manifest=[]
with ZipFile(archive,'w',compression=ZIP_DEFLATED,compresslevel=6) as z:
    for name,path in files.items():
        z.write(path,name)
with ZipFile(archive) as z:
    assert z.testzip() is None and set(z.namelist())==set(files)
    for name,path in files.items():
        raw=path.read_bytes()
        assert z.read(name)==raw
        if '--local' in sys.argv:
            with urlopen('http://127.0.0.1:8152/'+name,timeout=10) as response:
                assert response.read()==raw,name
        manifest.append(sha256(raw).hexdigest()+'  '+name)
(root/'ossuary/verification/SHA256SUMS').write_text('\n'.join(manifest)+'\n')
print('PASS ZIP size',archive.stat().st_size,'bytes')
print('PASS entries',len(files),'matched against dist', 'and local server' if '--local' in sys.argv else '')
