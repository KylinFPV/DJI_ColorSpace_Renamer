# -*- coding: utf-8 -*-
"""把绿色包目录打成 zip（排除 _history），并校验完整性。
用法: python tools/make_zip.py <stage_dir> <out_zip>
"""
import os
import sys
import zipfile


def main():
    stage, out = sys.argv[1], sys.argv[2]
    top = os.path.basename(os.path.normpath(stage))
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for root, dirs, files in os.walk(stage):
            dirs[:] = [d for d in dirs if d != '_history']
            for f in files:
                p = os.path.join(root, f)
                z.write(p, os.path.join(top, os.path.relpath(p, stage)))
    with zipfile.ZipFile(out) as z:
        bad = z.testzip()
        assert bad is None, bad
        n = len(z.namelist())
    print('ZIP OK: %s  %d bytes  %d files' % (out, os.path.getsize(out), n))


if __name__ == '__main__':
    main()
