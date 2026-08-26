#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "============================================================"
echo " SPACEWIRE COMPLETE GATEWARE BUILD"
echo "============================================================"
echo
echo "This will build:"
echo "  1. Main board"
echo "  2. Mock camera"
echo

echo "============================================================"
echo " BUILDING MAIN BOARD"
echo "============================================================"

"$REPO_ROOT/scripts/build_main.sh" "$@"

echo
echo "============================================================"
echo " BUILDING MOCK CAMERA"
echo "============================================================"

"$REPO_ROOT/scripts/build_camera.sh" "$@"

echo
echo "============================================================"
echo " ALL BUILDS SUCCESSFUL"
echo "============================================================"
echo
echo "Main board:"
echo "  $REPO_ROOT/build/main_board/bitstream/mpfs_bitstream.spi"
echo "  $REPO_ROOT/build/main_board/bitstream/mpfs_dtbo.spi"
echo
echo "Mock camera:"
echo "  $REPO_ROOT/build/mock_camera/bitstream/mpfs_bitstream.spi"
echo "  $REPO_ROOT/build/mock_camera/bitstream/mpfs_dtbo.spi"
echo
echo "============================================================"
