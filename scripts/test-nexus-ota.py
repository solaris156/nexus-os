#!/usr/bin/env python3
"""Exercise the same redundant boot-control record used by U-Boot ppslot."""
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
HEADER = ROOT / "external/package/nexus-bootctl/src/ppbc.h"
UPDATER = ROOT / "external/package/nexus-base/nexus-update"

HARNESS = r"""
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "ppbc.h"

static void commit(uint8_t *two, const uint8_t *out, unsigned int at)
{
    memcpy(two + at * PPBC_SECTOR_BYTES, out, PPBC_SECTOR_BYTES);
}

int main(void)
{
    uint8_t two[PPBC_COPIES_BYTES] = {0}, out[PPBC_SECTOR_BYTES];
    unsigned int at = 0, slot = 0, good = 0;
    struct ppbc_record record;
    int result;

    result = ppbc_select(two, out, &at, &slot, &good);
    if (result != PPBC_NORMAL || slot != PPBC_SLOT_A || good != PPBC_SLOT_A)
        return 1;

    if (ppbc_set_trial(two, PPBC_SLOT_A, PPBC_SLOT_B, 3, out, &at))
        return 2;
    commit(two, out, at);

    result = ppbc_select(two, out, &at, &slot, &good);
    if (result != PPBC_TRIAL || slot != PPBC_SLOT_B || good != PPBC_SLOT_A)
        return 3;
    commit(two, out, at);

    result = ppbc_select(two, out, &at, &slot, &good);
    if (result != PPBC_TRIAL || slot != PPBC_SLOT_B)
        return 4;
    commit(two, out, at);
    result = ppbc_select(two, out, &at, &slot, &good);
    if (result != PPBC_TRIAL || slot != PPBC_SLOT_B)
        return 5;
    commit(two, out, at);

    result = ppbc_select(two, out, &at, &slot, &good);
    if (result != PPBC_FALLBACK || slot != PPBC_SLOT_A || good != PPBC_SLOT_A)
        return 6;
    if (ppbc_mark_failed(two, PPBC_SLOT_A, out, &at))
        return 7;
    commit(two, out, at);
    if (ppbc_read(two, &record) < 0 || record.trial || record.last != PPBC_LAST_FAILED)
        return 8;

    if (ppbc_set_trial(two, PPBC_SLOT_A, PPBC_SLOT_B, 1, out, &at))
        return 9;
    commit(two, out, at);
    result = ppbc_select(two, out, &at, &slot, &good);
    if (result != PPBC_TRIAL || slot != PPBC_SLOT_B)
        return 10;
    commit(two, out, at);
    if (ppbc_mark_good(two, PPBC_SLOT_B, out, &at))
        return 11;
    commit(two, out, at);
    if (ppbc_read(two, &record) < 0 || record.good != PPBC_SLOT_B ||
        record.trial || record.last != PPBC_LAST_PASSED)
        return 12;

    puts("A/B boot-control record tests passed.");
    return 0;
}
"""

def main():
    if not HEADER.is_file() or not UPDATER.is_file():
        raise SystemExit("A/B boot control sources are missing")
    updater = UPDATER.read_text()
    for token in ("sha256sum", "ppbootctl trial", "/dev/mmcblk0p2", "/dev/mmcblk0p4",
                  "cmp -n", "root=/dev/mmcblk0p"):
        if token not in updater:
            raise SystemExit(f"A/B updater missing safety check: {token}")
    with tempfile.TemporaryDirectory(prefix="nexus-ota-test-") as tmp:
        source = Path(tmp) / "test.c"
        binary = Path(tmp) / "test"
        source.write_text(HARNESS)
        subprocess.run(["cc", "-std=c11", "-Wall", "-Wextra", "-Werror",
                        "-I", str(HEADER.parent), str(source), "-o", str(binary)], check=True)
        subprocess.run([str(binary)], check=True)
    print("NEXUS A/B OTA tests passed.")

if __name__ == "__main__":
    main()
