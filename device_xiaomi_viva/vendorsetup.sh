#!/bin/bash
#
# SPDX-License-Identifier: Apache-2.0
#

export FOX_BUILD_DEVICE="${FOX_BUILD_DEVICE:-viva}"
export FOX_AB_DEVICE=1

# The working recovery uses the MediaTek Beanpod Keymaster 4.1 HAL.
export OF_DEFAULT_KEYMASTER_VERSION=4.1

# This tree uses a prebuilt kernel and DTB.
export OF_FORCE_PREBUILT_KERNEL=1

# FOX_* build variables must be exported from a shell script, not BoardConfig.mk.
export FOX_ENABLE_APP_MANAGER=1
export FOX_USE_BASH_SHELL=1
export FOX_USE_NANO_EDITOR=1
export FOX_USE_TAR_BINARY=1
export FOX_USE_SED_BINARY=1
export FOX_USE_XZ_UTILS=1
export FOX_USE_ZSTD_BINARY=1
export FOX_DELETE_AROMAFM=1
