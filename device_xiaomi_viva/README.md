# Android device tree for Redmi viva (viva)

```
#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#
```

## Recovery-specific storage and crypto policy

- This recovery reserves the OEM `rescue` partition and intentionally omits it from `recovery.fstab`; do not expose it as `/cache` or include it in normal wipe/format actions.
- `TW_SKIP_ADDITIONAL_FSTAB := true` prevents the stock MTK fstab alias (`rescue -> /cache`) from being reintroduced at runtime.
- `/data` uses FBE v2 with metadata encryption at `/metadata/vold/metadata_encryption`.
- Recovery crypto uses the matching Android 13 Beanpod Keymaster 4.1, Gatekeeper, Microtrust TEE libraries, and the 26 TAs listed in `proprietary-files.txt`.
- The CI preparation script downloads the official Global Android 13 package `OS1.0.4.0.TGDMIXM`, verifies its MD5, extracts only `vendor.img`, and stages the required blobs into the recovery ramdisk. No vendor binaries are committed to this repository.
