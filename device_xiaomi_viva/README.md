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

- The OEM `rescue` partition is not a cache partition. It is intentionally absent from `recovery.fstab`; do not map it to `/cache` or expose it to normal wipe/format actions.
- `TW_SKIP_ADDITIONAL_FSTAB := true` prevents the stock MTK fstab alias (`rescue -> /cache`) from being reintroduced at runtime.
- `/data` uses FBE v2 with metadata encryption at `/metadata/vold/metadata_encryption`.
- Recovery crypto uses the matching Android 13 Beanpod Keymaster 4.1, Gatekeeper, Microtrust TEE libraries, and the 26 TAs listed in `proprietary-files.txt`.
- The CI preparation script downloads the official Global Android 13 package `OS1.0.4.0.TGDMIXM`, verifies its MD5, extracts only `vendor.img`, and stages the required blobs into the recovery ramdisk. No vendor binaries are committed to this repository.
