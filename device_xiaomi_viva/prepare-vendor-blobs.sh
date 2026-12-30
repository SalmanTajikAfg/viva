#!/usr/bin/env bash
# Download the matching official Android 13 ROM, extract vendor blobs, and
# stage the MediaTek Keymaster/Gatekeeper/TEE files for the recovery ramdisk.
set -euo pipefail

DEVICE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_ROOT="$(cd "$DEVICE_DIR/../../.." && pwd)"
WORK_DIR="${1:-$ANDROID_ROOT}"
ROM_URL="https://bigota.d.miui.com/OS1.0.4.0.TGDMIXM/miui_VIVAGlobal_OS1.0.4.0.TGDMIXM_711b120a23_13.0.zip"
ROM_MD5="711b120a23b0b1bace3faa29c11817f3"
ROM_ZIP="$WORK_DIR/viva_android13_vendor_source.zip"
VENDOR_OUT="$WORK_DIR/viva_vendor_payload"
MOUNT_ROOT="$WORK_DIR/viva_vendor_mount"

cleanup() {
    if mountpoint -q "$MOUNT_ROOT/vendor" 2>/dev/null; then
        sudo umount "$MOUNT_ROOT/vendor" || true
    fi
    rm -rf "$ROM_ZIP" "$VENDOR_OUT" "$MOUNT_ROOT"
}
trap cleanup EXIT

mkdir -p "$WORK_DIR" "$VENDOR_OUT" "$MOUNT_ROOT/vendor"

if [[ ! -f "$(go env GOPATH)/bin/payload-dumper-go" ]]; then
    go install github.com/ssut/payload-dumper-go@c3a50ba8d784764c06143c1f82971cd81a77f9d6
fi
DUMPER="$(go env GOPATH)/bin/payload-dumper-go"
if [[ ! -x "$DUMPER" ]]; then
    echo "payload-dumper-go was not installed" >&2
    exit 1
fi

echo "Downloading official viva Android 13 vendor source..."
curl --fail --location --retry 5 --retry-delay 5 --retry-all-errors "$ROM_URL" -o "$ROM_ZIP"
echo "$ROM_MD5  $ROM_ZIP" | md5sum --check -

echo "Extracting only the vendor partition from the verified OTA..."
"$DUMPER" -p vendor -o "$VENDOR_OUT" "$ROM_ZIP"
if [[ ! -s "$VENDOR_OUT/vendor.img" ]]; then
    echo "The OTA did not produce vendor.img" >&2
    exit 1
fi

if [[ ! -f "$ANDROID_ROOT/tools/extract-utils/extract_utils.sh" ]]; then
    mkdir -p "$ANDROID_ROOT/tools/extract-utils"
    git -C "$ANDROID_ROOT/tools/extract-utils" init
    git -C "$ANDROID_ROOT/tools/extract-utils" remote add origin https://github.com/LineageOS/android_tools_extract-utils.git
    git -C "$ANDROID_ROOT/tools/extract-utils" fetch --depth=1 origin 80ddefe4e410184327201e0cef910cb447e1e1fb
    git -C "$ANDROID_ROOT/tools/extract-utils" checkout --detach FETCH_HEAD
fi

echo "Mounting the vendor image read-only for blob extraction..."
sudo mount -o loop,ro,noload "$VENDOR_OUT/vendor.img" "$MOUNT_ROOT/vendor"

# Verify that the extracted partition is the exact firmware used by the blob manifest.
BUILD_PROP="$MOUNT_ROOT/vendor/build.prop"
if [[ ! -f "$BUILD_PROP" ]]; then
    BUILD_PROP="$MOUNT_ROOT/vendor/etc/build.prop"
fi
if [[ ! -f "$BUILD_PROP" ]] || ! grep -Fq "Redmi/viva_global/viva:12/SP1A.210812.016/V816.0.4.0.TGDMIXM:user/release-keys" "$BUILD_PROP"; then
    echo "Vendor fingerprint does not match the device-reported Android 12 vendor build" >&2
    exit 1
fi

cd "$DEVICE_DIR"
bash "$DEVICE_DIR/extract-files.sh" "$MOUNT_ROOT"

# VINTF declarations are configuration, not proprietary blobs, so stage them
# directly from the same verified vendor image.
VENDOR_STAGE="$ANDROID_ROOT/vendor/xiaomi/viva/proprietary/vendor"
mkdir -p "$VENDOR_STAGE/etc/vintf"
if [[ ! -f "$MOUNT_ROOT/vendor/etc/vintf/manifest.xml" ]]; then
    echo "The matching vendor image has no VINTF manifest" >&2
    exit 1
fi
cp -a "$MOUNT_ROOT/vendor/etc/vintf/." "$VENDOR_STAGE/etc/vintf/"

# These AOSP/MediaTek HAL files are present in the stock vendor image but are
# intentionally not listed as proprietary blobs by the Lineage extraction list.
for rel in \
    bin/hw/android.hardware.gatekeeper@1.0-service \
    lib64/hw/android.hardware.gatekeeper@1.0-impl.so \
    lib64/hw/gatekeeper.default.so \
    lib64/hw/libSoftGatekeeper.so \
    lib64/hw/vendor.mediatek.hardware.keymaster_attestation@1.1-impl.so; do
    if [[ -f "$MOUNT_ROOT/vendor/$rel" ]]; then
        install -D -m 0644 "$MOUNT_ROOT/vendor/$rel" "$VENDOR_STAGE/$rel"
        case "$rel" in
            bin/hw/*) chmod 0755 "$VENDOR_STAGE/$rel" ;;
        esac
    fi
done
chmod 0755 "$VENDOR_STAGE/bin/hw/android.hardware.gatekeeper@1.0-service"
grep -R -q "android.hardware.keymaster" "$VENDOR_STAGE/etc/vintf"
grep -R -q "android.hardware.gatekeeper" "$VENDOR_STAGE/etc/vintf"
grep -R -q "vendor.microtrust.hardware.thh" "$VENDOR_STAGE/etc/vintf"

# Keep the firmware's own init definitions visible in CI logs for review.
for rc in \
    android.hardware.keymaster@4.1-service.beanpod.rc \
    microtrust.init_thh.rc \
    vendor.microtrust.hardware.thh@2.0-service.rc; do
    if [[ -f "$VENDOR_STAGE/etc/init/$rc" ]]; then
        echo "===== STOCK VENDOR INIT: $rc ====="
        sed -n '1,220p' "$VENDOR_STAGE/etc/init/$rc"
    fi
done

echo "Staging the exact Android 13 Keymaster, Gatekeeper and TEE blobs..."
bash "$DEVICE_DIR/copy-recovery-blobs.sh" "$VENDOR_STAGE"

if [[ ! -f "$ANDROID_ROOT/vendor/xiaomi/viva/proprietary/vendor/bin/teei_daemon" ]]; then
    echo "The extracted vendor tree is missing teei_daemon" >&2
    exit 1
fi

# Fail closed if the recovery fstab or crypto service wiring regresses.
if grep -Eq '^/cache[[:space:]].*/by-name/rescue' "$DEVICE_DIR/recovery.fstab"; then
    echo "Unsafe Rescue-to-Cache mapping found in recovery.fstab" >&2
    exit 1
fi
grep -Eq '^/data[[:space:]].*fileencryption=.*v2.*keydirectory=/metadata/vold/metadata_encryption' "$DEVICE_DIR/recovery.fstab"
grep -q 'TW_SKIP_ADDITIONAL_FSTAB := true' "$DEVICE_DIR/BoardConfig.mk"
grep -q 'import /init.microtrust.rc' "$DEVICE_DIR/recovery/root/init.recovery.mt6781.rc"
grep -q 'service keymaster-4-1' "$DEVICE_DIR/recovery/root/init.recovery.mt6781.rc"
grep -q 'service gatekeeper-1-0' "$DEVICE_DIR/recovery/root/init.recovery.mt6781.rc"
test -x "$DEVICE_DIR/recovery/root/vendor/bin/teei_daemon"
test -x "$DEVICE_DIR/recovery/root/vendor/bin/hw/android.hardware.keymaster@4.1-service.beanpod"
test -x "$DEVICE_DIR/recovery/root/vendor/bin/hw/android.hardware.gatekeeper@1.0-service"
test -f "$DEVICE_DIR/recovery/root/vendor/lib64/hw/android.hardware.gatekeeper@1.0-impl.so"
test -f "$DEVICE_DIR/recovery/root/vendor/lib64/hw/gatekeeper.beanpod.so"
test -f "$DEVICE_DIR/recovery/root/vendor/etc/vintf/manifest.xml"

# Emit a reproducible audit of the exact firmware and staged recovery blobs.
AUDIT_FILE="$WORK_DIR/recovery-blob-audit.txt"
{
    echo "ROM_URL=$ROM_URL"
    echo "ROM_MD5=$ROM_MD5"
    grep -E 'V816.0.4.0.TGDMIXM|ro.vendor.build.fingerprint' "$BUILD_PROP" || true
    echo "TEE_TA_COUNT=$(find "$DEVICE_DIR/recovery/root/vendor/thh/ta" -maxdepth 1 -type f -name '*.ta' | wc -l)"
    echo "=== TEE TAs ==="
    find "$DEVICE_DIR/recovery/root/vendor/thh/ta" -maxdepth 1 -type f -name '*.ta' -print0 | sort -z | xargs -0 sha256sum
    echo "=== Keymaster / Gatekeeper / TEE ==="
    for rel in \
        vendor/bin/teei_daemon \
        vendor/bin/hw/android.hardware.keymaster@4.1-service.beanpod \
        vendor/bin/hw/android.hardware.gatekeeper@1.0-service \
        vendor/lib64/hw/android.hardware.gatekeeper@1.0-impl.so \
        vendor/lib64/hw/gatekeeper.beanpod.so \
        vendor/lib64/hw/kmsetkey.beanpod.so \
        vendor/lib64/libTEECommon.so \
        vendor/lib64/libteei_daemon_vfs.so \
        vendor/etc/vintf/manifest.xml; do
        sha256sum "$DEVICE_DIR/recovery/root/$rel"
    done
    echo "=== Recovery Fstab ==="
    sha256sum "$DEVICE_DIR/recovery.fstab"
} > "$AUDIT_FILE"

echo "Vendor extraction, FBE wiring and recovery blob staging validated."
