#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path
import shutil
import struct
import subprocess
import sys

repo = Path(__file__).resolve().parent.parent

src_root = repo / "mock_camera" / "device_tree" / "context-0"
work_root = repo / "build" / "mock_camera" / "dtbo" / "context-0"
output_dir = repo / "build" / "mock_camera" / "bitstream" / "LinuxProgramming"
output_file = output_dir / "mpfs_dtbo.spi"

overlays = [
    Path("CAPE/cape-gpios.dtso"),
    Path("CAPE/leds.dtso"),
    Path("M2/pcie.dtso"),
    Path("MSS/adc-mmc.dtso"),
]

if shutil.which("dtc") is None:
    sys.exit("ERROR: dtc not found")

if work_root.exists():
    shutil.rmtree(work_root)

work_root.mkdir(parents=True)
output_dir.mkdir(parents=True, exist_ok=True)

dtbo_files = []

for rel in overlays:
    source = src_root / rel

    if not source.exists():
        sys.exit(f"ERROR: missing overlay: {source}")

    dest = work_root / rel
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source, dest)

    dtbo = dest.with_suffix(".dtbo")

    print(f"DTC {rel}")

    subprocess.run(
        [
            "dtc",
            "-O", "dtb",
            "-I", "dts",
            "-o", str(dtbo),
            str(dest),
        ],
        check=True,
    )

    dtbo_files.append(dtbo)

#
# Build Microchip MCHP DTBO container.
#
contexts = 1
count = len(dtbo_files)

info_length = 12 + (8 * contexts) + (12 * count)
info = bytearray(info_length)

info[0:4] = b"MCHP"

descriptor_length = 12 + (4 * contexts) + (4 * count)

struct.pack_into("<I", info, 4, descriptor_length)
struct.pack_into("<H", info, 8, 0)
struct.pack_into("<H", info, 10, contexts)

dtbo_descriptor_start = 12 + (contexts * 4)

struct.pack_into("<I", info, 12, dtbo_descriptor_start)
struct.pack_into("<I", info, 16, count)

data_offset = 20 + (count * 12)

for index, dtbo in enumerate(dtbo_files):
    size = dtbo.stat().st_size

    struct.pack_into("<I", info, 20 + index * 12, data_offset)
    struct.pack_into("<I", info, 24 + index * 12, data_offset + size)
    struct.pack_into("<I", info, 28 + index * 12, size)

    data_offset += size

with output_file.open("wb") as out:
    out.write(info)

    for dtbo in dtbo_files:
        out.write(dtbo.read_bytes())

if output_file.read_bytes()[:4] != b"MCHP":
    sys.exit("ERROR: invalid mpfs_dtbo.spi header")

print()
print(f"Created: {output_file}")
print(f"Size:    {output_file.stat().st_size} bytes")
