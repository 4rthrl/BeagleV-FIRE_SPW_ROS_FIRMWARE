# Third-Party Notices

This repository includes and builds upon third-party open-source work.

## BeagleV-Fire Gateware

Portions of the FPGA design, project structure, constraints and
configuration are derived from the BeagleV-Fire gateware project.

Upstream:

    https://git.beagleboard.org/beaglev-fire/gateware

License:

    MIT

Copyright:

    Copyright (c) 2022 vauban353

The upstream MIT copyright and license notice are preserved in this
repository.

## SpaceWire Light

This repository contains portions of SpaceWire Light.

Upstream:

    https://github.com/freecores/spacewire_light

Original author:

    Joris van Rantwijk

Copyright:

    Copyright 2009-2013 Joris van Rantwijk

The non-GRLIB portions used by this project are distributed under the
GNU Lesser General Public License version 2.1 or later
(LGPL-2.1-or-later), as permitted by the upstream SpaceWire Light
license.

Relevant files include:

    spwlink.vhd
    spwpkg.vhd
    spwram.vhd
    spwrecvfront_generic.vhd
    spwrecv.vhd
    spwstream.vhd
    spwxmit.vhd

Copies of these files occur in the main-board and mock-camera exported
gateware source trees.

Some copies have been modified for integration with the BeagleV-Fire
SpaceWire demonstrator. Modified files remain licensed under
LGPL-2.1-or-later and carry modification notices.

## Microchip

The repository contains configuration and reconstruction information
intended for use with Microchip Libero SoC and PolarFire SoC tools.

Microchip software, catalog IP and proprietary tooling are not licensed
under this repository's open-source licenses and must be obtained under
the applicable Microchip terms.
