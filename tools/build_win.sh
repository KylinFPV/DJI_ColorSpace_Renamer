#!/usr/bin/env bash
# Win onedir 绿色包构建（已验证配方，可重复执行）
# 用法: bash tools/build_win.sh [版本号，默认取 app.py 横幅版本]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
towin() { command -v cygpath >/dev/null 2>&1 && cygpath -m "$1" || echo "$1"; }
SRC="$(towin "$(cd "$HERE/.." && pwd)")"
OUT="$(towin "${DJI_OUT:-$(cd "$HERE/../.." && pwd)/DJI_ColorSpace_Renamer_binary}")"
PY="${DJI_PYTHON:-C:/Users/mckyl/.workbuddy/binaries/python/envs/default/Scripts/python.exe}"

VER="${1:-$("$PY" -c 'import re,pathlib,sys; s=pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"); print(re.search(r"v(\d+\.\d+\.\d+)",s).group(1))' "$SRC/app.py")}"
NAME="DJI_ColorSpace_Renamer_v${VER}_win64"
BUILD="$OUT/_build_${VER}_$(date +%H%M%S)"
PYI_OUT="$BUILD/DJI_ColorSpace_Renamer"
STAGE="$BUILD/$NAME"

echo "版本=$VER  输出=$OUT/$NAME.zip  build=$BUILD"
mkdir -p "$BUILD"

"$PY" -m PyInstaller --noconfirm --onedir \
  --name DJI_ColorSpace_Renamer \
  --distpath "$BUILD" --workpath "$BUILD/work" --specpath "$BUILD" \
  --add-data "$SRC/web;web" \
  --add-data "$SRC/picker.ps1;." \
  --collect-all imageio_ffmpeg --collect-all PIL \
  "$SRC/app.py"

# 顶层直接放 exe + _internal（与 v3.04.03 布局一致），去掉 PyInstaller 的额外嵌套层
mv "$PYI_OUT" "$STAGE"

# README-EXE.txt：中英绿色包说明
cat > "$STAGE/README-EXE.txt" <<EOF
DJI ColorSpace Renamer v${VER} - Windows 64-bit 绿色版
========================================================
解压到任意非只读目录（勿放 C:\\Program Files），双击 DJI_ColorSpace_Renamer.exe 即用。
内置 Python / Pillow / FFmpeg，无需安装任何依赖。
_history 撤销记录写在 exe 所在目录，该目录需可写。
仍推荐 Python 源码版：可让你自己的 AI 按需改源码。

Unzip to any writable folder (NOT C:\\Program Files), run DJI_ColorSpace_Renamer.exe.
Python / Pillow / FFmpeg are bundled; no installation needed.
_history is written next to the exe - the folder must be writable.
The Python source version is still recommended so your AI can modify it.
EOF

"$PY" - "$STAGE" "$OUT/$NAME.zip" <<'PY'
import os, sys, zipfile
stage, out = sys.argv[1], sys.argv[2]
top = os.path.basename(stage)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for root, dirs, files in os.walk(stage):
        dirs[:] = [d for d in dirs if d != '_history']
        for f in files:
            p = os.path.join(root, f)
            z.write(p, os.path.join(top, os.path.relpath(p, stage)))
with zipfile.ZipFile(out) as z:
    bad = z.testzip()
    assert bad is None, bad
print('ZIP OK:', out, os.path.getsize(out), 'bytes', len(z.namelist()), 'files')
PY
