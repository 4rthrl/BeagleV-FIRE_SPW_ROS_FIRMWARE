# Development and Build Guide

This document describes how to set up a new development PC, rebuild both SpaceWire FPGA images, modify the gateware safely, and understand what each script does.

## 1. Repository purpose

This repository contains reproducible source descriptions for two BeagleV-Fire FPGA configurations.

### Main board

`main_board/` is the gateware used on the BeagleV-Fire connected to the Linux/ROS side of the demonstrator. Its exported design contains the SpaceWire interface plus the APB/AXI/DMA-related logic used by the main board.

### Mock camera

`mock_camera/` is the gateware used on the second BeagleV-Fire. It implements the SpaceWire mock-camera side, including camera command handling, housekeeping/frame generation and SpaceWire transmission.

Both projects target:

```text
Family:   PolarFireSoC
Device:   MPFS025T
Package:  FCVG484
Range:    EXT
VHDL:     VHDL-2008
```

The recursive Libero root is:

```text
DEFAULT_7CFE21AE5790E8F36A9F43
```

## 2. What is tracked and what is generated

The source-of-truth is inside:

```text
main_board/
mock_camera/
scripts/
```

Generated work is written under:

```text
build/
```

`build/` is intentionally ignored by Git.

A typical design directory contains:

```text
<design>/
├── VERSION
├── build_and_program.tcl
├── create_project.tcl
├── constraints/
├── device_tree/
├── export_raw/
│   ├── components/
│   ├── hdl/
│   ├── hdl_source.tcl
│   └── *_recursive.tcl
├── hss/
├── mss/
└── programming/
```

Important roles:

- `export_raw/hdl/` — HDL source exported from the validated Libero hierarchy.
- `export_raw/components/` — Tcl descriptions of SmartDesign/components and catalog IP configuration.
- `export_raw/*_recursive.tcl` — recreates the full hierarchy.
- `constraints/` — portable input PDC/SDC files used by the project.
- `mss/MSS_Configuration.cfg` — source configuration used by `pfsoc_mss`.
- `mss/PF_SOC_MSS.cfg` — known-good generated MSS configuration used as a reproducibility check.
- `hss/hss-envm-wrapper-bm1-p0.hex` — HSS image placed in eNVM.
- `device_tree/context-0/` — device-tree overlay source files.
- `programming/spiflash.cfg` — SPI flash programming configuration.
- `VERSION` — last successfully built programming design version.

Libero reports `PF_SOC_MSS` as an unsupported recursive-export core. This is expected. The build regenerates the MSS component separately with `pfsoc_mss` and imports the resulting `.cxz` before recreating the recursive hierarchy.

## 3. Required equipment

### To build only

No BeagleV-Fire board is required. You need:

- x86-64 Linux development PC
- enough disk space for a full Libero installation and generated FPGA project
- working Libero license

The repository has been validated with **Ubuntu 22** and **Libero SoC 2025.2**.

### To flash and test

For a complete two-board demonstration:

- 2 × BeagleV-Fire
- USB-C cable(s) for power/serial access
- Ethernet/network access for SSH
- the SpaceWire electrical interface/cape/PCB and cable used by the project

For normal gateware updates, no JTAG programmer is required. BeagleBoard recommends the Linux gateware update path.

For recovery from a soft-bricked board, BeagleBoard also documents FlashPro/Tag-Connect programming. Treat this as a recovery path, not the normal workflow.

## 4. Install the host tools

### 4.1 Basic Ubuntu packages

```bash
sudo apt update
sudo apt install git python3 device-tree-compiler
```

The repository scripts use only the Python standard library. They do not require the Python packages used by the full upstream BeagleV-Fire gateware builder.

Verify:

```bash
git --version
python3 --version
dtc --version
```

### 4.2 Install Libero SoC

Install Microchip Libero SoC **2025.2** with PolarFire SoC support and a valid Libero license.

Microchip download page:

https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/fpga-software-downloads

Microchip MSS Configurator page:

https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/soc-fpga/polarfire-soc-mss-configurator

The PolarFire SoC MSS Configurator is integrated into Libero 2025.1 and newer, so a Libero 2025.2 installation provides the `pfsoc_mss` tool used by this repository.

Useful BeagleBoard installation references:

- Ubuntu 20.04/22.04, Microchip 2025.1 tools:
  https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/setup-mchp-fpga-tools-2025-1/mchp-fpga-2025-1-tools-install-guide.html
- Ubuntu 24.04 Libero setup:
  https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/libero-setup-ubuntu-24.04.html

Those guides may show a different Libero version in example paths. Use the paths belonging to your installed 2025.2 version.

### 4.3 License and environment

A working Libero license is mandatory. Follow the Microchip/BeagleBoard license setup instructions for your license type.

Before building, these commands must work from the terminal:

```bash
command -v libero
command -v pfsoc_mss
command -v dtc
command -v python3
```

The first two must point into the Microchip tool installation or a setup script must add them to `PATH`.

Depending on the license setup, variables such as `LM_LICENSE_FILE` and `SNPSLMD_LICENSE_FILE` may also be required.

BeagleBoard provides setup-script examples in the installation guides. Source your Microchip setup script in every new shell before building, for example:

```bash
source /path/to/setup-microchip-tools.sh
```

Then verify:

```bash
libero
pfsoc_mss
```

You may close the GUI after confirming Libero starts.

## 5. Clone and build on a new PC

```bash
git clone https://github.com/4rthrl/BeagleV-FIRE_SPW_ROS_FIRMWARE.git spacewire-libero-firmware
cd spacewire-libero-firmware
```

Build only the main board:

```bash
./scripts/build_main.sh
```

Build only the mock camera:

```bash
./scripts/build_camera.sh
```

Build both:

```bash
./scripts/build_all.sh
```

`build_all.sh` runs the main-board build first and waits until it exits before starting the mock-camera build. It is therefore compatible with a single Libero license.

### Non-interactive version selection

A version can be supplied explicitly:

```bash
./scripts/build_main.sh --version 2012
./scripts/build_camera.sh --version 2012
```

or:

```bash
./scripts/build_all.sh --version 2012
```

An explicit version must be greater than the last successful version stored in the relevant `VERSION` file.

## 6. What a full build actually does

`build_main.sh` and `build_camera.sh` perform the same high-level flow for their design.

1. Check that `libero`, `pfsoc_mss`, `dtc`, `python3` and checksum tools are available.
2. Read the last successful design version from `<design>/VERSION`.
3. Propose `VERSION + 1` or accept `--version`.
4. Verify the stored HSS image against the expected SHA-256.
5. Verify that all required source files exist.
6. **Delete the generated `build/<design>/` directory.**
7. Regenerate `PF_SOC_MSS.cxz` from `MSS_Configuration.cfg`.
8. Compare the generated MSS configuration against the known-good `PF_SOC_MSS.cfg`.
9. Create a new Libero project with `<design>/create_project.tcl`.
10. Import the MSS component.
11. Recreate the HDL/IP/SmartDesign hierarchy from `export_raw/`.
12. Import/organize the active constraints and derive timing constraints.
13. Configure the programming design version and silicon signature.
14. Run synthesis.
15. Run place and route.
16. Run timing verification.
17. Fail the build if successful timing verification is not found.
18. Add the Boot Mode 1 HSS image as an eNVM client.
19. Generate programming data/programming file.
20. Export `mpfs_bitstream.spi`.
21. Compile the `.dtso` sources with `dtc`.
22. Package the compiled overlays into the Microchip `MCHP` `mpfs_dtbo.spi` container.
23. Verify both final files exist and are non-empty.
24. Write `BUILD_INFO.txt` with the version and hashes.
25. Update `<design>/VERSION` **only after the entire build succeeds**.

Final output:

```text
build/<design>/bitstream/
├── BUILD_INFO.txt
├── mpfs_bitstream.spi
├── mpfs_dtbo.spi
└── LinuxProgramming/
```

## 7. Design-version rule

Do not reuse the same design version for changed gateware.

BeagleV-Fire's HSS/System Controller programming flow uses the gateware design version when deciding whether an FPGA/eNVM reprogram is required. A new image with an unchanged or older version can therefore appear not to flash as expected.

The wrapper scripts prevent accidental back-level builds:

```text
current VERSION -> proposed VERSION + 1
```

and update the stored version only after a successful full build.

Do not manually decrease `main_board/VERSION` or `mock_camera/VERSION`.

Official background:

https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/upgrade-gateware.html

## 8. Editing workflow A: work interactively in Libero

This is convenient for exploring the design, changing SmartDesign connections, or debugging a modification.

### Step 1: generate a project

Run the normal build once:

```bash
./scripts/build_main.sh
```

or:

```bash
./scripts/build_camera.sh
```

The generated project is:

```text
build/main_board/libero/BVF_GATEWARE_025T.prjx
```

or:

```text
build/mock_camera/libero/BVF_GATEWARE_025T.prjx
```

### Step 2: open the generated project

```bash
libero build/main_board/libero/BVF_GATEWARE_025T.prjx
```

or:

```bash
libero build/mock_camera/libero/BVF_GATEWARE_025T.prjx
```

You can now inspect/edit HDL, SmartDesign blocks and connections in Libero.

BeagleBoard has a useful general introduction to this workflow:

https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/exploring-gateware-design-libero.html

### Critical warning: generated projects are disposable

**Do not treat `build/<design>/libero/` as permanent source.**

The next call to:

```bash
./scripts/build_main.sh
```

or:

```bash
./scripts/build_camera.sh
```

removes the entire corresponding `build/<design>/` directory before recreating it.

Therefore:

> Any change made only inside the generated Libero project will be deleted by the next full scripted build.

Before running a full build again, move/export the intended change back into the tracked source tree.

### Recommended way to preserve a Libero GUI change

For HDL-only changes, copy the final HDL back to:

```text
<design>/export_raw/hdl/
```

For changes to ports, component configuration or SmartDesign connectivity, do **not** try to maintain a large generated Tcl file by hand unless the change is very small.

Instead:

1. Finish and validate the change in Libero.
2. Select the root SmartDesign:
   `DEFAULT_7CFE21AE5790E8F36A9F43`.
3. Perform a **recursive Tcl export** to a new, empty temporary directory.
4. Confirm `Unsupported_Cores_List.txt` contains only `PF_SOC_MSS`.
5. Inspect the exported HDL/component files.
6. Replace the relevant `<design>/export_raw/` contents with the new export.
7. Copy any changed active PDC/SDC inputs into `<design>/constraints/`.
8. Commit the source change.
9. Run the normal full build from scratch.

This makes the reproducible repository the source of truth again.

### Quick experimental build without recreating the project

If you intentionally want to test an uncommitted GUI edit before exporting it, do **not** run the full wrapper, because it will delete the project.

You can build the already-open/generated project with the programming Tcl directly:

```bash
BUILD_VERSION=<new-version> \
libero SCRIPT:main_board/build_and_program.tcl
```

or:

```bash
BUILD_VERSION=<new-version> \
libero SCRIPT:mock_camera/build_and_program.tcl
```

Then generate the matching DTBO package:

```bash
python3 scripts/build_main_dtbo.py
```

or:

```bash
python3 scripts/build_camera_dtbo.py
```

The temporary outputs are under:

```text
build/<design>/bitstream/LinuxProgramming/
```

This is an **experimental path only**. It does not provide all the wrapper checks or automatically update the tracked `VERSION` file. Export/preserve the change and return to the normal full wrapper before committing/releasing it.

## 9. Editing workflow B: change the tracked source directly

This is the preferred workflow for changes that can be expressed directly in the repository source.

### HDL implementation change, same interfaces

Edit or replace the relevant file in:

```text
main_board/export_raw/hdl/
```

or:

```text
mock_camera/export_raw/hdl/
```

If the entity/module ports and SmartDesign interfaces do not change, the existing component Tcl will normally remain valid.

Then run:

```bash
./scripts/build_main.sh
```

or:

```bash
./scripts/build_camera.sh
```

### HDL interface, ports or SmartDesign changes

If you add/remove ports or change SmartDesign connections, the corresponding component Tcl also changes.

The safest workflow is:

```text
edit in Libero
-> validate
-> recursive-export root SmartDesign
-> replace export_raw/
-> full scripted build
```

Do not copy only the VHDL if the SmartDesign/component description also changed.

### Constraint changes

Portable constraint inputs are stored under:

```text
<design>/constraints/
```

These include the active:

```text
fic_clocks.sdc
fp/*.pdc
io/*.pdc
```

Do not copy generated files such as:

```text
*_derived_constraints.sdc
pre/
*.log
*.def
run_tao_ag.tcl
```

unless the build architecture is deliberately changed to require them.

### MSS changes

The MSS source is:

```text
<design>/mss/MSS_Configuration.cfg
```

The wrapper regenerates:

```text
PF_SOC_MSS.cxz
```

with `pfsoc_mss`.

It also compares the generated:

```text
PF_SOC_MSS.cfg
```

against the committed known-good reference:

```text
<design>/mss/PF_SOC_MSS.cfg
```

If you intentionally modify `MSS_Configuration.cfg`, the build will probably stop at this comparison until the expected generated configuration is reviewed and updated.

Do not simply bypass the comparison. Regenerate the MSS, inspect the difference, and only then update the committed reference.

### HSS/eNVM change

The HSS input is:

```text
<design>/hss/hss-envm-wrapper-bm1-p0.hex
```

The build verifies this file against a hard-coded SHA-256 in the corresponding wrapper.

If the HSS image is intentionally changed:

1. replace the `.hex`;
2. calculate its new hash;
3. update `EXPECTED_HSS_SHA256` in the relevant `build_*.sh`;
4. verify the eNVM assumptions are still correct;
5. run a complete build.

The current programming flow uses Boot Mode 1 and places the HSS client at:

```text
0x20220000
```

### Device-tree changes

Current overlay sources are:

```text
CAPE/cape-gpios.dtso
CAPE/leds.dtso
M2/pcie.dtso
MSS/adc-mmc.dtso
```

They are compiled with `dtc` and packed into `mpfs_dtbo.spi`.

If the Linux-visible FPGA peripherals change, update the relevant `.dtso`.

If you add or remove an overlay, also update the fixed overlay list in:

```text
scripts/build_main_dtbo.py
scripts/build_camera_dtbo.py
```

as appropriate.

### SPI programming configuration

The SPI flash configuration is:

```text
<design>/programming/spiflash.cfg
```

Do not change it unless the target programming architecture intentionally changes.

## 10. Useful script reference

### `scripts/build_main.sh`

Complete reproducible main-board build. Deletes/recreates `build/main_board/`.

### `scripts/build_camera.sh`

Complete reproducible mock-camera build. Deletes/recreates `build/mock_camera/`.

### `scripts/build_all.sh`

Runs main board first, waits for completion, then runs mock camera. There is no background/parallel Libero invocation.

### `main_board/create_project.tcl` / `mock_camera/create_project.tcl`

Creates a fresh Libero project, configures the device/VHDL mode, imports constraints and MSS, sources the recursive export, sets the root and derives constraints.

It does not synthesize or place-and-route by itself.

### `main_board/build_and_program.tcl` / `mock_camera/build_and_program.tcl`

Opens the reconstructed project, sets programming version/signature, runs synthesis, place-and-route and timing verification, adds HSS/eNVM, generates the programming file, and exports the FPGA SPI file.

### `scripts/build_main_dtbo.py` / `scripts/build_camera_dtbo.py`

Compiles the device-tree overlays with `dtc` and packages them into `mpfs_dtbo.spi`.

## 11. Troubleshooting

### `libero: command not found`

The Microchip environment has not been sourced or Libero is not on `PATH`.

```bash
source /path/to/setup-microchip-tools.sh
command -v libero
```

### `pfsoc_mss: command not found`

Make sure the Libero 2025.2 installation's executable directories are on `PATH`.

The MSS Configurator is included with recent Libero releases.

### License checkout failure

Check the license setup and environment variables. If using a local floating-license daemon, confirm it is running and that `LM_LICENSE_FILE` points to it.

Use the official Microchip/BeagleBoard license guide rather than changing the build scripts.

### `dtc not found`

```bash
sudo apt install device-tree-compiler
```

### MSS configuration differs

This check is intentional. Determine whether:

- the wrong `pfsoc_mss`/Libero version is being used; or
- `MSS_Configuration.cfg` was intentionally changed.

Do not automatically overwrite the known-good reference without review.

### Timing failure

A build is not considered successful unless Libero reports that timing constraints were met.

Inspect:

```text
build/<design>/libero_build.log
```

and the generated Libero timing reports.

### GUI changes disappeared

They were made only inside `build/<design>/libero/` and the wrapper recreated the directory.

Recover from version control/backups if possible, then use the export workflow described above.

### Only one Libero license is available

Use:

```bash
./scripts/build_all.sh
```

It builds sequentially, not in parallel.

Do not start `build_main.sh` and `build_camera.sh` manually in two terminals at the same time.

## 12. Upstream documentation

BeagleBoard's gateware documentation is the best reference for the platform-specific background:

- BeagleV-Fire documentation:
  https://docs.beagleboard.org/boards/beaglev/fire/index.html
- Demos / gateware documentation index:
  https://docs.beagleboard.org/boards/beaglev/fire/05-demos.html
- Gateware full build flow:
  https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/gateware-full-flow.html
- Exploring gateware with Libero:
  https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/exploring-gateware-design-libero.html
- Upgrade gateware:
  https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/upgrade-gateware.html
- Microchip FPGA tools installation:
  https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/setup-mchp-fpga-tools-2025-1/mchp-fpga-2025-1-tools-install-guide.html
- Ubuntu 24.04 Libero setup:
  https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/libero-setup-ubuntu-24.04.html

The upstream guides describe the general BeagleV-Fire build system. This repository deliberately stores a smaller, validated source set and reconstructs the two project-specific Libero designs directly.

## 13. Related ROS/SpaceROS software

Gateware is only one part of the demonstration.

ROS 2 / SpaceROS packages, gateway software, GUI and board-side deployment support are kept in:

https://github.com/4rthrl/beaglev-fire-spacewire-demo

Use that repository for the software side after the appropriate gateware image has been programmed.
