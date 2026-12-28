# Stable BaseOS build for RG40XX H

## Pinned upstream

- Repository: https://github.com/pvaibhav/BaseOS
- Submodule path: `upstream/BaseOS`
- Branch line: `stable`
- Version: `1.7.2`
- Pinned stable branch commit: `7034be106eb32eee4979056f6bfa5fe63c10f75d`
- Device target: `rg40xxh`

The checked-in submodule gitlink is the source of truth. Do not silently advance it to a moving branch head. Review upstream changes and update the pin intentionally.

Upstream's current `CONTRIBUTING.md` branch table still describes `stable` as the 1.5.x line, while the pinned stable branch currently contains `VERSION=1.7.2`. We therefore verify both the exact git commit and the VERSION file in the build script rather than trusting the branch label alone.

## Build and tests

The reproducible baseline job runs:

1. SHA-256 verified prepared vendor input restore for `rg40xxh`.
2. BaseOS unit and policy tests.
3. Docker regression/integration tests.
4. Prepared-input tests.
5. Bootloader emulation tests.
6. One-worker RG40XX H image build.
7. QEMU boot and update round-trip tests.
8. SHA-256 generation for the image and update payload.

Run locally from the NEXUS repository root:

```sh
git submodule update --init --recursive
sh ./scripts/build-baseos-rg40xxh.sh
```

The build requires Docker with working Linux containers, network access for the prepared bundle and pinned build inputs, and enough free disk space for container layers and image work files.

## Output

The CI artifact is named `baseos-stable-rg40xxh-1.7.2` and contains:

- `baseos-rg40xxh-1.7.2.img.zip`
- `baseos-rg40xxh-1.7.2.bosupd`
- `SHA256SUMS`

This is the tested upstream BaseOS hardware baseline, not yet a complete NEXUS OS release. The upstream image intentionally has no frontend. NEXUS UI and emulator packages are added only after the clean baseline build passes.

## Firmware and redistribution

BaseOS uses unmodified Anbernic stock kernel, bootloader, modules, GPU userspace and firmware harvested from vendor images. These are not covered by BaseOS's MIT license. Keep upstream license notices and source references. Do not publish a redistributed image until the rights and license terms for every harvested vendor component have been reviewed. The prepared-input download is hash-verified by upstream build tooling.

## Hardware acceptance

QEMU and emulation tests do not replace testing on a physical RG40XX H. Before calling the baseline hardware-verified, test:

- cold boot and restart;
- display and both known panel revisions;
- all buttons, D-pad and analog sticks;
- speakers, headphone output and Bluetooth audio;
- Wi-Fi, Bluetooth, HDMI and USB/ADB;
- TF1/TF2 detection, suspend/resume and charging behavior;
- battery reporting, thermals and sustained gameplay.

Keep the original SD card untouched as a recovery path.
