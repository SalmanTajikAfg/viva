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
replace_once(
    omni / "build/soong/Android.bp",
    'name: "generated_kernel_includes",',
    'name: "omni_generated_kernel_includes",',
)
replace_once(
    omni / "build/soong/Android.bp",
    '    generated_headers: ["generated_kernel_includes"],',
    '    generated_headers: ["omni_generated_kernel_includes"],',
)
replace_once(
    omni / "build/soong/Android.bp",
    '    export_generated_headers: ["generated_kernel_includes"],',
    '    export_generated_headers: ["omni_generated_kernel_includes"],',
)
replace_once(
    omni / "build/soong/Android.bp",
    'name: "generated_kernel_headers",',
    'name: "omni_generated_kernel_headers",',
)
