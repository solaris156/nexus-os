# RG40XX H panel firmware sources

The two panel descriptions and the generator are adapted from PaperPlaneOS at
commit `0ea4e485c7ed91df84a8af4f9077f150ef0f0199`.

Upstream files:
- `devices/rg40xxh/panels/anbernic,rg40xx-panel.json`
- `devices/rg40xxh/panels/anbernic,rg40xx-v2-panel.json`
- `tools/make_panel_h700.py`

The generator creates version-1 `.panel` firmware files at package build time.
The NEXUS package installs them under `/lib/firmware/panels/`, which is the
path requested by the upstream `panel-mipi-dpi-spi` driver.

The JSON source notes retain the hardware-table provenance and timing details.
The two tables are not interchangeable: a wrong table can produce a black,
pink or corrupted display. The selected DTB must match the physical panel.

PaperPlaneOS project license: GPL-3.0-only. See LICENSE.
