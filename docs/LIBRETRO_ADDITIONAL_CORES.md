# Additional libretro recipes

Added three separately pinned and licensed cores to NEXUS:
- Nestopia: d071ee07c39b5501bb7de5122beae05e11649fc6, GPL-2.0, COPYING.
- QuickNES: 26bb785c9deddb66a17717b21bb4e328f03ade32, GPL-2.0, LICENSE.
- Fuse: 17dc5532aa29448a764a922a1b99f57d5e308dde, GPL-3.0, LICENSE.

The component CI builds these packages alongside FCEUmm, Gambatte and mGBA.
They remain optional and are not enabled in the default image. Build success
will not establish emulator performance or game compatibility on H700; those
require runtime testing.
