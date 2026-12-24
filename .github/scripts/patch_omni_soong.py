#!/usr/bin/env python3

import sys
from pathlib import Path


def replace_once(path: Path, old: str, new: str) -> None:
    text = path.read_text()
    count = text.count(old)
    if count != 1:
        raise SystemExit(f"Expected one occurrence of {old!r} in {path}, found {count}")
    path.write_text(text.replace(old, new, 1))


omni = Path(sys.argv[1])
replace_once(
    omni / "build/soong/generator/generator.go",
    'pctx = android.NewPackageContext("android/soong/generator")',
    'pctx = android.NewPackageContext("omnirom/soong/generator")',
)

blueprint = omni / "build/soong/Android.bp"
text = blueprint.read_text()
marker = 'omni_generator {\n    name: "generated_kernel_includes",'
count = text.count(marker)
if count != 1:
    raise SystemExit(f"Expected one Omni kernel-header block in {blueprint}, found {count}")
blueprint.write_text(text.split(marker, 1)[0].rstrip() + "\n")
