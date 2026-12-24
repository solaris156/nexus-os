# NEXUS aria2 package

Optional source-built aria2 CLI package for the ARM64 NEXUS OS target.

- Upstream: https://github.com/aria2/aria2
- Pinned version: 1.37.0
- Install path: /usr/bin/aria2c
- Intended download storage: /userdata

This recipe deliberately disables optional BitTorrent, Metalink, WebSocket,
XML, database and SSH2 integrations to reduce dependencies on the H700 target.
RPC is not enabled by a service or startup script.

Before enabling this package in a release image:
1. Confirm the official source archive SHA-256.
2. Add the verified digest to nexus-aria2.hash.
3. Build with the project's pinned Buildroot revision/toolchain.
4. Verify HTTPS downloads, redirect handling, resume, output path permissions,
   and RAM/CPU use on the physical RG40XX H.

A package recipe is not evidence that the binary has compiled or run on hardware.
