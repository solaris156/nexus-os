# Boot and SD card layout

This component contains reference genimage and extlinux configuration. Partition sizes, offsets, labels and boot paths must be reconciled with NEXUS update/rollback design before use. Never treat generated images as hardware-validated.

Source snapshot: `solaris156/rg40xxh-os` main, commit `251951f78968ead3b7509a18c3f9c937c9c564d2`.

This branch is intentionally isolated from other component branches. Changes should be tested here and proposed to the integration branch through a dedicated pull request.
