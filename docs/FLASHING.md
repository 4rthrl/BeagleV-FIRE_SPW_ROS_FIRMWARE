# Flashing the BeagleV-Fire

This document describes how to transfer and program the two generated SPI files onto the correct BeagleV-Fire board.

## 1. Required files

A successful build produces:

```text
mpfs_bitstream.spi
mpfs_dtbo.spi
```

Main-board files:

```text
build/main_board/bitstream/mpfs_bitstream.spi
build/main_board/bitstream/mpfs_dtbo.spi
```

Mock-camera files:

```text
build/mock_camera/bitstream/mpfs_bitstream.spi
build/mock_camera/bitstream/mpfs_dtbo.spi
```

Do not mix the main-board FPGA SPI with the mock-camera FPGA SPI.

The DTBO package is currently common to both designs, but treat the two build directories as complete pairs so a future device-tree change does not accidentally create a mismatched installation.

## 2. Important design-version warning

Every new gateware build must use a newer programming design version.

The build scripts manage this automatically using:

```text
main_board/VERSION
mock_camera/VERSION
```

The default choice is the previous successful version plus one.

This is important because the BeagleV-Fire HSS/System Controller uses the design version when deciding whether the FPGA/eNVM content must be reprogrammed.

Do not manually reuse or decrease a version for a changed image.

BeagleBoard documents the same behavior in its gateware-upgrade guide:

https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/upgrade-gateware.html

## 3. Connect to the board

Normal options are:

- Ethernet + SSH
- USB-C networking/SSH
- USB-C serial terminal

BeagleBoard documents USB networking, SSH and the serial console in:

https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/upgrade-gateware.html

For Ethernet, substitute the actual board address:

```bash
ssh <user>@<board-ip>
```

For serial on a Linux host, identify the USB serial device and connect at 115200 baud, for example:

```bash
screen /dev/ttyACM0 115200
```

## 4. Project custom updater

The project development image includes the custom on-board updater:

```text
/opt/microchip/gateware/update-gateware.sh
```

The interface used during development is:

```bash
/opt/microchip/gateware/update-gateware.sh <bitstream.spi> <device-tree.spi>
```

A straightforward main-board transfer is:

### Ubuntu host

```bash
cd spacewire-libero-firmware

scp \
  build/main_board/bitstream/mpfs_bitstream.spi \
  build/main_board/bitstream/mpfs_dtbo.spi \
  <user>@<board-ip>:/tmp/
```

### BeagleV-Fire

```bash
sudo /opt/microchip/gateware/update-gateware.sh \
  /tmp/mpfs_bitstream.spi \
  /tmp/mpfs_dtbo.spi
```

For the mock-camera board:

### Ubuntu host

```bash
scp \
  build/mock_camera/bitstream/mpfs_bitstream.spi \
  build/mock_camera/bitstream/mpfs_dtbo.spi \
  <user>@<camera-board-ip>:/tmp/
```

### Mock-camera BeagleV-Fire

```bash
sudo /opt/microchip/gateware/update-gateware.sh \
  /tmp/mpfs_bitstream.spi \
  /tmp/mpfs_dtbo.spi
```

If the installed project image has a different revision of `update-gateware.sh`, inspect the script before use:

```bash
ls -l /opt/microchip/gateware/update-gateware.sh
head -80 /opt/microchip/gateware/update-gateware.sh
```

Use the interface implemented by the installed image.

## 5. Official BeagleBoard update route

For a stock/recent BeagleV-Fire image, BeagleBoard recommends the Linux `change-gateware.sh` flow under:

```text
/usr/share/beagleboard/gateware/
```

The official documentation describes both installed gateware configurations and using a copied bitstream directory.

Official guide:

https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/upgrade-gateware.html

General Libero/gateware exploration guide:

https://docs.beagleboard.org/boards/beaglev/fire/demos-and-tutorials/gateware/exploring-gateware-design-libero.html

Follow the official command form appropriate to the board image/package version.

## 6. Do not interrupt programming

Do not power off or reset the BeagleV-Fire while gateware is being programmed.

The normal Linux programming flow writes the gateware/device-tree image to SPI flash and triggers the required reboot/programming sequence. BeagleBoard notes that this can take a couple of minutes and that the board should be allowed to reboot by itself.

After it returns, reconnect over SSH/serial and verify that the expected design/software is running.

## 7. Which image goes to which board

### Main board

Flash:

```text
build/main_board/bitstream/mpfs_bitstream.spi
build/main_board/bitstream/mpfs_dtbo.spi
```

This board is the Linux/ROS side of the SpaceWire demonstrator.

### Mock camera

Flash:

```text
build/mock_camera/bitstream/mpfs_bitstream.spi
build/mock_camera/bitstream/mpfs_dtbo.spi
```

This board emulates the remote SpaceWire camera.

## 8. Software after flashing

The FPGA image is only the hardware side.

For ROS 2 / SpaceROS, the gateway, GUI and project board-side software, use:

https://github.com/4rthrl/beaglev-fire-spacewire-demo

That repository should be treated as the software/deployment companion to this gateware repository.

## 9. Recovery

The normal Linux update method is preferred because it requires no extra programmer.

If a bad image prevents the normal Linux flow from working, use the BeagleBoard recovery/programming documentation. Recovery may require a Microchip FlashPro programmer and the appropriate Tag-Connect cable.

Start from the BeagleV-Fire demos documentation:

https://docs.beagleboard.org/boards/beaglev/fire/05-demos.html

and specifically the "Flashing gateware and Linux image" / recovery documentation for the current board image and tool version.
