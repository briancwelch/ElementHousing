"""Refresh only vendor coordinates from reviewed MIT sources, without executing Lua."""
import argparse
import hashlib
from pathlib import Path

from import_housing_data import ROOT, lua_string, read_source
from lua_data import read_table

REVISION = "71647ff539f0d32328887d20c1c304e3724da975"
IMPORTED = "2026-10-19"
SOURCE = f"https://github.com/VamooseDevelopment/housing-decor-guide/blob/{REVISION}"
HASHES = {
    "HDGR_VendorAugment.lua": "809e6fe4da687db6e5c86f6d544defc44d02dee3c1b48333d7d8fb2343496fbb",
    "LICENSE": "82525e52ca7130c148e304e06e4a9e1416603c0d10f3d7b7ae2fab804dd2ba2e",
}


def import_vendors(directory):
    """Validate pinned literals, preserve attribution, and emit native map coordinates."""
    for name, digest in HASHES.items():
        if hashlib.sha256((directory / name).read_bytes()).hexdigest() != digest:
            raise ValueError(f"Unexpected source revision: {name}")
    license_text = read_source(directory, "LICENSE")
    vendors = read_table(read_source(directory, "HDGR_VendorAugment.lua"), "HDGR_VendorAugment")
    rows, seen, skipped = [], set(), 0
    for key, vendor in sorted(vendors.items()):
        if not isinstance(key, (int, float)) or key != int(key):
            raise ValueError("Invalid vendor identity")
        key = int(key)
        name, zone = vendor.get("name"), vendor.get("zone")
        map_id, x, y = (vendor.get(field) for field in ("mapID", "x", "y"))
        if x is None or y is None:
            skipped += 1
            continue
        if (not isinstance(key, int) or not isinstance(name, str) or not name
                or not isinstance(zone, str) or not zone or not isinstance(map_id, int) or map_id <= 0
                or not isinstance(x, (int, float)) or not isinstance(y, (int, float))
                or not 0 <= x <= 100 or not 0 <= y <= 100 or x == y == 0
                or vendor.get("faction", "N") not in ("A", "H", "N")):
            raise ValueError(f"Invalid vendor coordinate: {key}")
        identity = (name.lower(), map_id, x, y)
        if identity in seen:
            continue
        seen.add(identity)
        fields = [f"name = {lua_string(name)}", f"zone = {lua_string(zone)}", f"mapID = {map_id}",
                  f"x = {x / 100:.6f}", f"y = {y / 100:.6f}",
                  f"faction = {lua_string(vendor.get('faction', 'N'))}"]
        if key > 0:
            fields.append(f"npcID = {key}")
        if vendor.get("note"):
            fields.append(f"note = {lua_string(vendor['note'])}")
        rows.append("    { " + ", ".join(fields) + " },")
    if len(rows) < 243:
        raise ValueError("Vendor import is unexpectedly incomplete")
    output = ROOT / "Data"
    header = ("local _, EH = ...\n-- Derived from Vamoose's MIT-licensed Housing Decor Guide.\n"
              f"-- Source revision: {REVISION}; imported {IMPORTED}.\n"
              "-- See Data/VENDOR-SOURCES.md and Data/LICENSE-HousingDecorGuide.txt.\n")
    (output / "Vendors.lua").write_text(header + "EH.vendorLibrary = {\n" + "\n".join(rows) + "\n}\n", encoding="utf-8")
    (output / "LICENSE-HousingDecorGuide.txt").write_text(license_text, encoding="utf-8")
    checksums = "\n".join(f"- `{name}`: `{digest}`" for name, digest in HASHES.items())
    (output / "VENDOR-SOURCES.md").write_text(f"""# Bundled vendor coordinates

Refreshed {IMPORTED} from [Vamoose's Housing Decor Guide]({SOURCE}/data/HDGR_VendorAugment.lua), revision `{REVISION}`, under the MIT license in `LICENSE-HousingDecorGuide.txt`.

{len(rows)} distinct positions; {skipped} records without coordinates omitted. Percentages become native 0-1 coordinates. Negative upstream IDs remain internal placeholders and are never exported as NPC IDs. Duplicate positions are combined. Conditional holiday/endeavor notes are retained.

Catalog source lines identify sellers; this data supplies coordinates without merchant visits. Plural vendor lines and both native line separators are supported. Ambiguous names require the corresponding vendor block's zone, or native map/zone evidence when that block has no zone. Known faction restrictions are respected. Positions do not establish current inventory, price, phasing, or unlock requirements. Native tracking and merchant observations retain priority.

To reproduce, download `data/HDGR_VendorAugment.lua` and `LICENSE` at the revision above into a local directory and run `python tools/import_vendor_data.py --source-dir <directory>`. For a later refresh, review the new source and update this script's revision, date, and hashes first. No downloaded Lua is executed; only literal tables are parsed. Review the diff and run `tests/run.py`.

Source SHA-256:

{checksums}
""", encoding="utf-8")
    print(f"Imported {len(rows)} vendor positions; {skipped} without coordinates omitted")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", type=Path, required=True)
    import_vendors(parser.parse_args().source_dir)
