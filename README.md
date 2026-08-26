# BeagleV-Fire SpaceWire Gateware

Reproducible Libero SoC build sources for the two FPGA images used by the BeagleV-Fire SpaceWire demonstrator:

- `main_board/` — BeagleV-Fire acting as the SpaceWire/ROS side, including the SpaceWire APB/DMA path.
- `mock_camera/` — second BeagleV-Fire acting as a mock SpaceWire camera.

The repository reconstructs each Libero project from exported Tcl/HDL, regenerates the PolarFire SoC MSS component, runs synthesis/place-and-route/timing verification, adds the HSS eNVM client, and produces the two files required for Linux gateware programming:

```text
mpfs_bitstream.spi
mpfs_dtbo.spi
```

## Quick start

Prerequisites:

- Linux host
- Microchip Libero SoC **2025.2** with a working license
- `libero` and `pfsoc_mss` available on `PATH`
- Python 3
- Device Tree Compiler (`dtc`)
- Git

On Ubuntu:

```bash
sudo apt update
sudo apt install git python3 device-tree-compiler
```

After installing/configuring Libero and its license:

```bash
git clone https://github.com/4rthrl/BeagleV-FIRE_SPW_ROS_FIRMWARE.git spacewire-libero-firmware
cd spacewire-libero-firmware

./scripts/build_main.sh
./scripts/build_camera.sh
```

Or build both sequentially:

```bash
./scripts/build_all.sh
```

`build_all.sh` does **not** run two Libero jobs in parallel, so it is suitable for a single Libero license.

Final artifacts:

```text
build/main_board/bitstream/mpfs_bitstream.spi
build/main_board/bitstream/mpfs_dtbo.spi

build/mock_camera/bitstream/mpfs_bitstream.spi
build/mock_camera/bitstream/mpfs_dtbo.spi
```

Each build proposes `last successful VERSION + 1`. Do not reuse an old design version for a new image: the BeagleV-Fire programming flow uses the design version to decide whether the FPGA must be reprogrammed.

## Editing gateware

There are two supported workflows:

1. **Edit the generated project in Libero** for interactive development/debugging.
2. **Edit/update the repository source files** and use the reproducible build scripts.

**Important:** `build/main_board/` and `build/mock_camera/` are generated directories. The full build scripts delete and recreate the relevant build directory. Changes made only inside a generated Libero project will therefore be lost on the next full scripted build.

See [docs/DEVELOPMENT_GUIDE.md](docs/DEVELOPMENT_GUIDE.md) before changing HDL, SmartDesign, constraints, MSS, HSS or device-tree files.

## Flashing

See [docs/FLASHING.md](docs/FLASHING.md) for the project updater, the official BeagleBoard programming route, version-number warning, and recovery references.

## Related software

The ROS 2 / SpaceROS gateway, GUI and board-side software for the demonstrator are kept separately:

https://github.com/4rthrl/beaglev-fire-spacewire-demo

## Upstream references

- BeagleV-Fire documentation: https://docs.beagleboard.org/boards/beaglev/fire/index.html
- BeagleV-Fire demos and gateware guides: https://docs.beagleboard.org/boards/beaglev/fire/05-demos.html
- Microchip FPGA software downloads: https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/fpga-software-downloads

## License

This is a mixed-license open-source project.

- Original project code and build scripts: Apache-2.0
- BeagleV-Fire-derived gateware: MIT
- SpaceWire Light RTL: LGPL-2.1-or-later

See [LICENSE.md](LICENSE.md) and
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for details.

Microchip Libero SoC and Microchip FPGA/IP components are separate
third-party tools/IP and remain subject to their applicable Microchip
license terms.
