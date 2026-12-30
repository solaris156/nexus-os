# NEXUS OS — Testing Strategy

## Goal
Catch regressions before branches are integrated and distinguish repository validation from actual image builds and hardware tests.

## Test layers
1. Repository structure and metadata validation.
2. Shell/Python static checks and formatting.
3. Buildroot configuration validation.
4. Package build tests and full image builds.
5. Image layout and checksum verification.
6. Emulator and launcher smoke tests.
7. Physical RG40XX H tests.

## CI reporting
For each run record workflow name, commit SHA, branch, trigger, conclusion, failed step, and artifact availability. A successful structure-validation workflow must never be reported as a successful OS build.

## Device test matrix
- Cold boot and reboot.
- Display, brightness, input, and audio.
- Battery and charging.
- Wi-Fi and Bluetooth.
- ROM scanning and emulator launch/exit.
- Save/load state and last-game resume.
- Suspend/resume.
- Secondary SD card.
- Recovery and update rollback.

## Artifacts
Publish logs, configuration summaries, image checksums, and build artifacts only when produced successfully. Avoid publishing secrets or user data.

## Acceptance
Every release candidate has a reproducible commit, a completed full build, verified image checksums, and a documented physical-device test report.
