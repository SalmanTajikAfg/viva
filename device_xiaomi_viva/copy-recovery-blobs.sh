#!/usr/bin/env bash
# Stage the device's Android 13 MediaTek security blobs into the recovery ramdisk.
# Run after extract-files.sh has populated vendor/xiaomi/viva/proprietary.
set -euo pipefail

DEVICE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
RECOVERY_ROOT="$DEVICE_DIR/recovery/root"
VENDOR_ROOT="${1:-$DEVICE_DIR/../../../vendor/xiaomi/viva/proprietary/vendor}"

if [[ ! -d "$VENDOR_ROOT" ]]; then
    echo "Missing extracted vendor directory: $VENDOR_ROOT" >&2
    exit 1
fi

copy_blob() {
    local source="$1" destination="$2" mode="${3:-0644}"
    if [[ ! -f "$VENDOR_ROOT/$source" ]]; then
        echo "Missing required viva vendor blob: $source" >&2
        exit 1
    fi
    install -D -m "$mode" "$VENDOR_ROOT/$source" "$RECOVERY_ROOT/$destination"
}

copy_optional() {
    local source="$1" destination="$2" mode="${3:-0644}"
    if [[ -f "$VENDOR_ROOT/$source" ]]; then
        install -D -m "$mode" "$VENDOR_ROOT/$source" "$RECOVERY_ROOT/$destination"
    else
        echo "Optional vendor blob not present: $source"
    fi
}

# TEE daemon and Keymaster service.
copy_blob bin/teei_daemon vendor/bin/teei_daemon 0755
copy_blob bin/hw/android.hardware.keymaster@4.1-service.beanpod vendor/bin/hw/android.hardware.keymaster@4.1-service.beanpod 0755
copy_blob bin/hw/android.hardware.gatekeeper@1.0-service vendor/bin/hw/android.hardware.gatekeeper@1.0-service 0755
copy_blob lib64/hw/android.hardware.gatekeeper@1.0-impl.so vendor/lib64/hw/android.hardware.gatekeeper@1.0-impl.so
copy_blob bin/kmsetkey vendor/bin/kmsetkey 0755
copy_blob lib64/hw/gatekeeper.default.so vendor/lib64/hw/gatekeeper.default.so
copy_blob lib64/hw/libSoftGatekeeper.so vendor/lib64/hw/libSoftGatekeeper.so
copy_optional lib64/hw/vendor.mediatek.hardware.keymaster_attestation@1.1-impl.so vendor/lib64/hw/vendor.mediatek.hardware.keymaster_attestation@1.1-impl.so
copy_blob bin/init_thh vendor/bin/init_thh 0755
copy_blob bin/hw/vendor.microtrust.hardware.thh@2.0-service vendor/bin/hw/vendor.microtrust.hardware.thh@2.0-service 0755

# Beanpod Gatekeeper, Keymaster helper and Microtrust TEE libraries.
copy_blob lib64/hw/gatekeeper.beanpod.so vendor/lib64/hw/gatekeeper.beanpod.so
copy_blob lib64/hw/kmsetkey.beanpod.so vendor/lib64/hw/kmsetkey.beanpod.so
copy_blob lib64/libkmsetkey.so vendor/lib64/libkmsetkey.so
copy_blob lib64/libTEECommon.so vendor/lib64/libTEECommon.so
copy_blob lib64/libgz_gp_client.so vendor/lib64/libgz_gp_client.so
copy_blob lib64/libgz_uree.so vendor/lib64/libgz_uree.so
copy_blob lib64/libimsg_log.so vendor/lib64/libimsg_log.so
copy_blob lib64/libteei_daemon_vfs.so vendor/lib64/libteei_daemon_vfs.so
copy_blob lib64/libthha.so vendor/lib64/libthha.so
copy_blob lib64/libthhclient.so vendor/lib64/libthhclient.so
copy_blob lib64/vendor.microtrust.hardware.thh@2.0.so vendor/lib64/vendor.microtrust.hardware.thh@2.0.so
copy_blob lib64/vendor.mediatek.hardware.keymaster_attestation@1.0.so vendor/lib64/vendor.mediatek.hardware.keymaster_attestation@1.0.so
copy_blob lib64/vendor.mediatek.hardware.keymaster_attestation@1.1.so vendor/lib64/vendor.mediatek.hardware.keymaster_attestation@1.1.so
copy_blob lib64/wechat.beanpod.so vendor/lib64/wechat.beanpod.so

# Copy the complete firmware TA set. Do not mix TAs from different firmware builds.
mkdir -p "$RECOVERY_ROOT/vendor/thh/ta"
find "$RECOVERY_ROOT/vendor/thh/ta" -maxdepth 1 -type f -name "*.ta" -delete
if [[ ! -f "$VENDOR_ROOT/thh/ta/0102030405060708090a0b0c0d0e0f10.ta" ]]; then echo "Missing TEE TA: 0102030405060708090a0b0c0d0e0f10.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/0102030405060708090a0b0c0d0e0f10.ta" "$RECOVERY_ROOT/vendor/thh/ta/0102030405060708090a0b0c0d0e0f10.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/020f0000000000000000000000000000.ta" ]]; then echo "Missing TEE TA: 020f0000000000000000000000000000.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/020f0000000000000000000000000000.ta" "$RECOVERY_ROOT/vendor/thh/ta/020f0000000000000000000000000000.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/05120000000000000000000000000000.ta" ]]; then echo "Missing TEE TA: 05120000000000000000000000000000.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/05120000000000000000000000000000.ta" "$RECOVERY_ROOT/vendor/thh/ta/05120000000000000000000000000000.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/06090000000000000000000000000000.ta" ]]; then echo "Missing TEE TA: 06090000000000000000000000000000.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/06090000000000000000000000000000.ta" "$RECOVERY_ROOT/vendor/thh/ta/06090000000000000000000000000000.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/08010203000000000000000000000000.ta" ]]; then echo "Missing TEE TA: 08010203000000000000000000000000.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/08010203000000000000000000000000.ta" "$RECOVERY_ROOT/vendor/thh/ta/08010203000000000000000000000000.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/08030000000000000000000000000000.ta" ]]; then echo "Missing TEE TA: 08030000000000000000000000000000.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/08030000000000000000000000000000.ta" "$RECOVERY_ROOT/vendor/thh/ta/08030000000000000000000000000000.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/08040000000000000000000000003419.ta" ]]; then echo "Missing TEE TA: 08040000000000000000000000003419.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/08040000000000000000000000003419.ta" "$RECOVERY_ROOT/vendor/thh/ta/08040000000000000000000000003419.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/08050000000000000000000000003419.ta" ]]; then echo "Missing TEE TA: 08050000000000000000000000003419.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/08050000000000000000000000003419.ta" "$RECOVERY_ROOT/vendor/thh/ta/08050000000000000000000000003419.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/08110000000000000000000000000000.ta" ]]; then echo "Missing TEE TA: 08110000000000000000000000000000.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/08110000000000000000000000000000.ta" "$RECOVERY_ROOT/vendor/thh/ta/08110000000000000000000000000000.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/14498ace2a8f11e880c8509a4c146f4c.ta" ]]; then echo "Missing TEE TA: 14498ace2a8f11e880c8509a4c146f4c.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/14498ace2a8f11e880c8509a4c146f4c.ta" "$RECOVERY_ROOT/vendor/thh/ta/14498ace2a8f11e880c8509a4c146f4c.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/3d08821c33a611e6a1fa089e01c83aa2.ta" ]]; then echo "Missing TEE TA: 3d08821c33a611e6a1fa089e01c83aa2.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/3d08821c33a611e6a1fa089e01c83aa2.ta" "$RECOVERY_ROOT/vendor/thh/ta/3d08821c33a611e6a1fa089e01c83aa2.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/40188311faf343488db888ad39496f9a.ta" ]]; then echo "Missing TEE TA: 40188311faf343488db888ad39496f9a.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/40188311faf343488db888ad39496f9a.ta" "$RECOVERY_ROOT/vendor/thh/ta/40188311faf343488db888ad39496f9a.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/5020170115e016302017012521300000.ta" ]]; then echo "Missing TEE TA: 5020170115e016302017012521300000.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/5020170115e016302017012521300000.ta" "$RECOVERY_ROOT/vendor/thh/ta/5020170115e016302017012521300000.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/655a4b46cd7711eaaafbf382a6988e7b.ta" ]]; then echo "Missing TEE TA: 655a4b46cd7711eaaafbf382a6988e7b.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/655a4b46cd7711eaaafbf382a6988e7b.ta" "$RECOVERY_ROOT/vendor/thh/ta/655a4b46cd7711eaaafbf382a6988e7b.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/7778c03fc30c4dd0a319ea29643d4d4b.ta" ]]; then echo "Missing TEE TA: 7778c03fc30c4dd0a319ea29643d4d4b.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/7778c03fc30c4dd0a319ea29643d4d4b.ta" "$RECOVERY_ROOT/vendor/thh/ta/7778c03fc30c4dd0a319ea29643d4d4b.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/86f623f6a2994dfdb560ffd3e5a62c29.ta" ]]; then echo "Missing TEE TA: 86f623f6a2994dfdb560ffd3e5a62c29.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/86f623f6a2994dfdb560ffd3e5a62c29.ta" "$RECOVERY_ROOT/vendor/thh/ta/86f623f6a2994dfdb560ffd3e5a62c29.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/8888c03fc30c4dd0a319ea29643d4d4b.ta" ]]; then echo "Missing TEE TA: 8888c03fc30c4dd0a319ea29643d4d4b.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/8888c03fc30c4dd0a319ea29643d4d4b.ta" "$RECOVERY_ROOT/vendor/thh/ta/8888c03fc30c4dd0a319ea29643d4d4b.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/8aaaf201246000007143fe4f7c823c80.ta" ]]; then echo "Missing TEE TA: 8aaaf201246000007143fe4f7c823c80.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/8aaaf201246000007143fe4f7c823c80.ta" "$RECOVERY_ROOT/vendor/thh/ta/8aaaf201246000007143fe4f7c823c80.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/93feffccd8ca11e796c7c7a21acb4932.ta" ]]; then echo "Missing TEE TA: 93feffccd8ca11e796c7c7a21acb4932.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/93feffccd8ca11e796c7c7a21acb4932.ta" "$RECOVERY_ROOT/vendor/thh/ta/93feffccd8ca11e796c7c7a21acb4932.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/abcd270ea5c44c58bcd3384a2fa2539e.ta" ]]; then echo "Missing TEE TA: abcd270ea5c44c58bcd3384a2fa2539e.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/abcd270ea5c44c58bcd3384a2fa2539e.ta" "$RECOVERY_ROOT/vendor/thh/ta/abcd270ea5c44c58bcd3384a2fa2539e.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/c09c9c5daa504b78b0e46eda61556c3a.ta" ]]; then echo "Missing TEE TA: c09c9c5daa504b78b0e46eda61556c3a.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/c09c9c5daa504b78b0e46eda61556c3a.ta" "$RECOVERY_ROOT/vendor/thh/ta/c09c9c5daa504b78b0e46eda61556c3a.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/c1882f2d885e4e13a8c8e2622461b2fa.ta" ]]; then echo "Missing TEE TA: c1882f2d885e4e13a8c8e2622461b2fa.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/c1882f2d885e4e13a8c8e2622461b2fa.ta" "$RECOVERY_ROOT/vendor/thh/ta/c1882f2d885e4e13a8c8e2622461b2fa.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/d78d338b1ac349e09f65f4efe179739d.ta" ]]; then echo "Missing TEE TA: d78d338b1ac349e09f65f4efe179739d.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/d78d338b1ac349e09f65f4efe179739d.ta" "$RECOVERY_ROOT/vendor/thh/ta/d78d338b1ac349e09f65f4efe179739d.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/d91f322ad5a441d5955110eda3272fc0.ta" ]]; then echo "Missing TEE TA: d91f322ad5a441d5955110eda3272fc0.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/d91f322ad5a441d5955110eda3272fc0.ta" "$RECOVERY_ROOT/vendor/thh/ta/d91f322ad5a441d5955110eda3272fc0.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/e5140b3376fa4c63ab18062caab2fb5c.ta" ]]; then echo "Missing TEE TA: e5140b3376fa4c63ab18062caab2fb5c.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/e5140b3376fa4c63ab18062caab2fb5c.ta" "$RECOVERY_ROOT/vendor/thh/ta/e5140b3376fa4c63ab18062caab2fb5c.ta"
if [[ ! -f "$VENDOR_ROOT/thh/ta/e97c270ea5c44c58bcd3384a2fa2539e.ta" ]]; then echo "Missing TEE TA: e97c270ea5c44c58bcd3384a2fa2539e.ta" >&2; exit 1; fi
install -m 0644 "$VENDOR_ROOT/thh/ta/e97c270ea5c44c58bcd3384a2fa2539e.ta" "$RECOVERY_ROOT/vendor/thh/ta/e97c270ea5c44c58bcd3384a2fa2539e.ta"

TA_COUNT="$(find "$RECOVERY_ROOT/vendor/thh/ta" -maxdepth 1 -type f -name '*.ta' | wc -l)"
if [[ "$TA_COUNT" -lt 26 ]]; then
    echo "Expected at least 26 firmware TAs; staged $TA_COUNT" >&2
    exit 1
fi


# Preserve the matching vendor VINTF declarations for the HIDL services.
if [[ -d "$VENDOR_ROOT/etc/vintf" ]]; then
    mkdir -p "$RECOVERY_ROOT/vendor/etc/vintf"
    cp -a "$VENDOR_ROOT/etc/vintf/." "$RECOVERY_ROOT/vendor/etc/vintf/"
fi

echo "Staged Keymaster 4.1, Gatekeeper, Microtrust TEE and $TA_COUNT TAs."
