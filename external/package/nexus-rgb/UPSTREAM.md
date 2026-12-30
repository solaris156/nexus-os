# NEXUS RGB backend provenance and hardware gate

The daemon, client, topology and MCU framing implementation in this directory
are adapted from nuubOS `package/nuubos/nuubos-rgb` at upstream revision
`ec5316301cf6e6ed68db0131c974382f8cd94232`.

Original project: https://github.com/nuubos/nuubOS
Original license: GPL-3.0-or-later. Copyright and SPDX notices are retained.

NEXUS changes:
- renamed the daemon/client and runtime socket to the NEXUS namespace;
- added a fail-closed Device Tree qualification gate;
- the daemon reports RGB unsupported unless the root DT contains the boolean
  property `nexus,rgb-power-path-qualified`.

## Why the gate is mandatory

The upstream H700 backend requests GPIO offsets 133 (PE5) and 263 (PI7) as
RGB power outputs. The current `test/nexus-os-build` RG40XX-H DTS assigns PI7 to
the `led-rgb` GPIO LED node. The exact PE5 electrical role is not yet
qualified on this branch. Requesting these lines directly could contend with
existing kernel ownership or drive an unrelated rail.

Therefore this branch deliberately does NOT add
`nexus,rgb-power-path-qualified` to the RG40XX-H DTS. The installed init
script checks `nexus-rgbd --supported`; without the property the daemon exits
before opening GPIO or UART devices. No hardware writes are permitted.

## Qualification still required

1. Confirm the exact RG40XX-H PCB revision and trace PE5/PI7 electrically.
2. Determine the actual RGB MCU and LED rail control pins without disturbing
   USB regulator ownership.
3. Confirm UART5 PH2/PH3 ownership and the MCU protocol on the physical unit.
4. Verify the 16-LED mapping and both ring directions with a current-limited,
   reversible test setup.
5. Only then add the qualification property and enable RGB effects.

The current ring mapping is copied from CubeXX. nuubOS explicitly marks the
RG40XX-H ring direction as not physically verified.
