#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

CAMERA_DIR="$REPO_ROOT/mock_camera"
BUILD_ROOT="$REPO_ROOT/build/mock_camera"
VERSION_FILE="$CAMERA_DIR/VERSION"

EXPECTED_HSS_SHA256="1b0444ad298b4c4deada24d6ed068de806ce4b1712f1b1974cdc235a350110ce"

REQUESTED_VERSION=""

usage() {
    echo "Usage:"
    echo "  ./scripts/build_camera.sh"
    echo "  ./scripts/build_camera.sh --version <number>"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --version)
            [[ $# -ge 2 ]] || {
                usage
                exit 2
            }
            REQUESTED_VERSION="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "ERROR: unknown argument: $1"
            usage
            exit 2
            ;;
    esac
done

echo "============================================================"
echo " Checking required tools"
echo "============================================================"

for tool in libero pfsoc_mss dtc python3 sha256sum; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: required tool not found: $tool"
        exit 1
    fi
done

echo "Required tools found."

if [[ ! -f "$VERSION_FILE" ]]; then
    echo "ERROR: VERSION file missing:"
    echo "  $VERSION_FILE"
    exit 1
fi

CURRENT_VERSION="$(tr -d '[:space:]' < "$VERSION_FILE")"

if [[ ! "$CURRENT_VERSION" =~ ^[0-9]+$ ]]; then
    echo "ERROR: invalid VERSION: $CURRENT_VERSION"
    exit 1
fi

DEFAULT_VERSION=$((CURRENT_VERSION + 1))

if [[ -n "$REQUESTED_VERSION" ]]; then
    BUILD_VERSION="$REQUESTED_VERSION"
else
    echo
    echo "Last successful version : $CURRENT_VERSION"
    echo "Default next version    : $DEFAULT_VERSION"
    echo

    read -r -p \
        "Press Enter for $DEFAULT_VERSION, or enter another version: " \
        answer

    BUILD_VERSION="${answer:-$DEFAULT_VERSION}"
fi

if [[ ! "$BUILD_VERSION" =~ ^[0-9]+$ ]]; then
    echo "ERROR: build version must be an integer"
    exit 1
fi

if (( BUILD_VERSION <= CURRENT_VERSION )); then
    echo "ERROR: new version must be greater than $CURRENT_VERSION"
    exit 1
fi

if (( BUILD_VERSION > 65535 )); then
    echo "ERROR: build version must be <= 65535"
    exit 1
fi

echo
echo "============================================================"
echo " MOCK CAMERA BUILD"
echo "============================================================"
echo "Current version : $CURRENT_VERSION"
echo "Build version   : $BUILD_VERSION"
echo "============================================================"
echo

if [[ -z "$REQUESTED_VERSION" ]]; then
    read -r -p "Continue with version $BUILD_VERSION? [Y/n] " answer

    case "${answer:-Y}" in
        Y|y|yes|YES)
            ;;
        *)
            echo "Build cancelled."
            exit 0
            ;;
    esac
fi

HSS="$CAMERA_DIR/hss/hss-envm-wrapper-bm1-p0.hex"

if [[ ! -f "$HSS" ]]; then
    echo "ERROR: HSS image missing:"
    echo "  $HSS"
    exit 1
fi

ACTUAL_HSS_SHA256="$(sha256sum "$HSS" | awk '{print $1}')"

if [[ "$ACTUAL_HSS_SHA256" != "$EXPECTED_HSS_SHA256" ]]; then
    echo "ERROR: HSS image checksum mismatch"
    echo "Expected: $EXPECTED_HSS_SHA256"
    echo "Actual:   $ACTUAL_HSS_SHA256"
    exit 1
fi

echo "HSS image verified."

for required in \
    "$CAMERA_DIR/mss/MSS_Configuration.cfg" \
    "$CAMERA_DIR/mss/PF_SOC_MSS.cfg" \
    "$CAMERA_DIR/create_project.tcl" \
    "$CAMERA_DIR/build_and_program.tcl" \
    "$CAMERA_DIR/programming/spiflash.cfg" \
    "$CAMERA_DIR/device_tree/context-0/CAPE/cape-gpios.dtso" \
    "$CAMERA_DIR/device_tree/context-0/CAPE/leds.dtso" \
    "$CAMERA_DIR/device_tree/context-0/M2/pcie.dtso" \
    "$CAMERA_DIR/device_tree/context-0/MSS/adc-mmc.dtso"
do
    if [[ ! -f "$required" ]]; then
        echo "ERROR: required source file missing:"
        echo "  $required"
        exit 1
    fi
done

echo
echo "============================================================"
echo " Cleaning generated build"
echo "============================================================"

rm -rf "$BUILD_ROOT"

mkdir -p \
    "$BUILD_ROOT/MSS" \
    "$BUILD_ROOT/bitstream/LinuxProgramming"

echo
echo "============================================================"
echo " Generating PolarFire SoC MSS"
echo "============================================================"

pfsoc_mss \
    -GENERATE \
    -CONFIGURATION_FILE:"$CAMERA_DIR/mss/MSS_Configuration.cfg" \
    -OUTPUT_DIR:"$BUILD_ROOT/MSS" \
    2>&1 | tee "$BUILD_ROOT/mss.log"

if [[ ! -s "$BUILD_ROOT/MSS/PF_SOC_MSS.cxz" ]]; then
    echo "ERROR: PF_SOC_MSS.cxz was not generated"
    exit 1
fi

if ! cmp -s \
    "$BUILD_ROOT/MSS/PF_SOC_MSS.cfg" \
    "$CAMERA_DIR/mss/PF_SOC_MSS.cfg"
then
    echo "ERROR: regenerated MSS configuration differs"
    echo "       from the known-good reference."
    exit 1
fi

echo "MSS configuration verified."

echo
echo "============================================================"
echo " Reconstructing fresh Libero project"
echo "============================================================"

libero SCRIPT:"$CAMERA_DIR/create_project.tcl" \
    2>&1 | tee "$BUILD_ROOT/create_project.log"

if [[ ! -f \
    "$BUILD_ROOT/libero/BVF_GATEWARE_025T.prjx" ]]
then
    echo "ERROR: reconstructed Libero project not found"
    exit 1
fi

echo
echo "============================================================"
echo " Building FPGA and programming image"
echo "============================================================"

BUILD_VERSION="$BUILD_VERSION" \
libero SCRIPT:"$CAMERA_DIR/build_and_program.tcl" \
    2>&1 | tee "$BUILD_ROOT/libero_build.log"

if ! grep -q \
    "Info: Timing constraints have been met." \
    "$BUILD_ROOT/libero_build.log"
then
    echo "ERROR: successful timing verification was not found"
    exit 1
fi

LIBERO_SPI="$BUILD_ROOT/bitstream/LinuxProgramming/mpfs_bitstream.spi"

if [[ ! -s "$LIBERO_SPI" ]]; then
    echo "ERROR: mpfs_bitstream.spi was not generated"
    exit 1
fi

echo
echo "Timing verification passed."
echo "FPGA SPI generated."

echo
echo "============================================================"
echo " Generating device-tree SPI"
echo "============================================================"

python3 "$REPO_ROOT/scripts/build_camera_dtbo.py" \
    2>&1 | tee "$BUILD_ROOT/dtbo.log"

LIBERO_DTBO="$BUILD_ROOT/bitstream/LinuxProgramming/mpfs_dtbo.spi"

if [[ ! -s "$LIBERO_DTBO" ]]; then
    echo "ERROR: mpfs_dtbo.spi was not generated"
    exit 1
fi

DTBO_MAGIC="$(head -c 4 "$LIBERO_DTBO")"

if [[ "$DTBO_MAGIC" != "MCHP" ]]; then
    echo "ERROR: mpfs_dtbo.spi has invalid MCHP header"
    exit 1
fi

#
# Put the two final deliverables directly in bitstream/.
#
FINAL_DIR="$BUILD_ROOT/bitstream"

cp "$LIBERO_SPI" \
   "$FINAL_DIR/mpfs_bitstream.spi"

cp "$LIBERO_DTBO" \
   "$FINAL_DIR/mpfs_dtbo.spi"

FINAL_SPI="$FINAL_DIR/mpfs_bitstream.spi"
FINAL_DTBO="$FINAL_DIR/mpfs_dtbo.spi"

#
# Record exactly what was built.
#
{
    echo "Mock-camera SpaceWire gateware"
    echo "design_version=$BUILD_VERSION"
    echo "silicon_signature=bea913b0"
    echo
    echo "SHA256:"
    sha256sum "$FINAL_SPI"
    sha256sum "$FINAL_DTBO"
    sha256sum "$HSS"
} > "$FINAL_DIR/BUILD_INFO.txt"

#
# Only consume a version after every build step succeeded.
#
printf '%s\n' "$BUILD_VERSION" > "$VERSION_FILE"

echo
echo "============================================================"
echo " BUILD SUCCESSFUL"
echo "============================================================"
echo "Design version: $BUILD_VERSION"
echo
echo "Final files:"
echo "  $FINAL_SPI"
echo "  $FINAL_DTBO"
echo
echo "SHA256:"
sha256sum "$FINAL_SPI" "$FINAL_DTBO"
echo
echo "VERSION updated to $BUILD_VERSION"
echo "============================================================"
