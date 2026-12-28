# Linux H700 kernel

This component contains the imported RG40XX H Linux 7.3.10 patch series (36 patches), kernel configuration snapshots and the upstream kernel checksum. It is an isolated reference import. It is not yet activated in the NEXUS defconfig. The linux.config header mismatch (7.3.5 vs selected source 7.3.10) must be resolved before activation. CI must verify archive SHA-256 and apply all patches with zero fuzz.

Source snapshot: `solaris156/rg40xxh-os` main, commit `251951f78968ead3b7509a18c3f9c937c9c564d2`.

This branch is intentionally isolated from other component branches. Changes should be tested here and proposed to the integration branch through a dedicated pull request.
