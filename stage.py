#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Stage CMake's runtime resources under the guest prefix."""
from pathlib import Path
import shutil,sys
build=Path(sys.argv[1])
src=Path(__file__).resolve().parent/'upstream'
prefix=build/'stage/usr'
(prefix/'bin').mkdir(parents=True,exist_ok=True)
shutil.copy2(build/'bin/cmake',prefix/'bin/cmake')
for name in ['Modules','Templates','Licenses','LICENSE.rst']:
    top=src/name
    for f in (top.rglob('*') if top.is_dir() else [top]):
        if not f.is_file(): continue
        dst=prefix/'share/cmake'/f.relative_to(src)
        # EFS directory entries permit 55 bytes. The obsolete extra generator
        # macro has a 60-byte name. Keep its include and module in sync.
        long='CMakeExtraGeneratorDetermineCompilerMacrosAndIncludeDirs'
        short='EDOSExtraGeneratorCompiler'
        dst=dst.with_name(dst.name.replace(long,short))
        if len(dst.name.encode())>55: raise ValueError(dst)
        dst.parent.mkdir(parents=True,exist_ok=True)
        dst.write_bytes(f.read_bytes().replace(long.encode(),short.encode()))
