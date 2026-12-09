"""Check release bytes and unpack the exact witness; does not prove feasibility."""
import argparse
import gzip
import hashlib
import json
import os
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parent

def sha(path):
    h = hashlib.sha256()
    with Path(path).open('rb') as f:
        for block in iter(lambda: f.read(1024 * 1024), b''):
            h.update(block)
    return h.hexdigest()

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('archive', type=Path, help='downloaded .txt.gz release asset')
    p.add_argument('--output', type=Path, default=ROOT/'data'/'certificate.txt')
    args = p.parse_args()
    meta = json.loads((ROOT/'artifact.json').read_text())
    asset = meta['release_asset']; witness = meta['witness']
    if args.archive.stat().st_size != asset['bytes'] or sha(args.archive) != asset['sha256']:
        raise ValueError('Compressed asset size/SHA256 mismatch')
    target = args.output.resolve()
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists():
        if target.stat().st_size != witness['bytes'] or sha(target) != witness['sha256']:
            raise ValueError('Existing output differs; refusing to overwrite it')
        print('WITNESS_ALREADY_PRESENT_SHA256_OK', target)
        return
    if shutil.disk_usage(target.parent).free < witness['bytes'] + 256*1024**2:
        raise OSError('Insufficient disk space for unpacking')
    temp = target.with_name(target.name + '.building')
    # Exclusive temporary file: interrupted attempts remain available for inspection.
    h = hashlib.sha256(); total = 0
    with temp.open('xb') as out, gzip.open(args.archive, 'rb') as src:
        for block in iter(lambda: src.read(1024*1024), b''):
            total += len(block)
            if total > witness['bytes']:
                raise ValueError('Unexpected decompressed size')
            out.write(block); h.update(block)
        out.flush(); os.fsync(out.fileno())
    if total != witness['bytes'] or h.hexdigest() != witness['sha256']:
        raise ValueError('Unpacked witness size/SHA256 mismatch')
    # Do not replace another output that appeared during decompression.
    os.link(temp, target); temp.unlink()
    print('WITNESS_UNPACKED_SHA256_OK', total, h.hexdigest())
    print('Next: julia --startup-file=no --project=. verify.jl')

if __name__ == '__main__':
    main()
