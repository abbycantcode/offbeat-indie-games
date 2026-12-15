"""Compare every public file on the production hostname to the local export."""
from hashlib import sha256
from pathlib import Path
from subprocess import run,check_output
import sys
from tempfile import TemporaryDirectory

base='https://ossuary.xf1l-labs.si/'
site=Path(__file__).resolve().parents[2]/'dist'
files=[f for f in sorted(site.rglob('*')) if f.is_file() and f.name!='_headers']
print(base)
with TemporaryDirectory() as tmp:
    # Reuse the TLS connection for this batch of small assets.
    args=['curl','--fail','--silent','--show-error','--retry','3','--retry-all-errors','--max-time','60','--fail-early']
    if '--public-dns' in sys.argv:
        host='ossuary.xf1l-labs.si'
        addresses=check_output(['dig','@8.8.8.8','+short',host,'A'],text=True).split()
        assert addresses and all(ip.count('.')==3 for ip in addresses)
        args.extend(['--resolve',host+':443:'+','.join(addresses)])
    for i,f in enumerate(files):
        path=f.relative_to(site).as_posix()
        uri=base+('' if path=='index.html' else path)
        args.extend(['--output',str(Path(tmp)/str(i)),uri])
    run(args,check=True)
    for i,f in enumerate(files):
        data=(Path(tmp)/str(i)).read_bytes()
        assert data==f.read_bytes(),f.name
        print(f'PASS {sha256(data).hexdigest()}  {f.relative_to(site).as_posix()}')
print('PASS',len(files),'HTTP assets identical to dist')
