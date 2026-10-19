# Bundled vendor coordinates

Refreshed 2026-10-19 from [Vamoose's Housing Decor Guide](https://github.com/VamooseDevelopment/housing-decor-guide/blob/71647ff539f0d32328887d20c1c304e3724da975/data/HDGR_VendorAugment.lua), revision `71647ff539f0d32328887d20c1c304e3724da975`, under the MIT license in `LICENSE-HousingDecorGuide.txt`.

283 distinct positions; 9 records without coordinates omitted. Percentages become native 0-1 coordinates. Negative upstream IDs remain internal placeholders and are never exported as NPC IDs. Duplicate positions are combined. Conditional holiday/endeavor notes are retained.

Catalog source lines identify sellers; this data supplies coordinates without merchant visits. Plural vendor lines and both native line separators are supported. Ambiguous names require the corresponding vendor block's zone, or native map/zone evidence when that block has no zone. Known faction restrictions are respected. Positions do not establish current inventory, price, phasing, or unlock requirements. Native tracking and merchant observations retain priority.

To reproduce, download `data/HDGR_VendorAugment.lua` and `LICENSE` at the revision above into a local directory and run `python tools/import_vendor_data.py --source-dir <directory>`. For a later refresh, review the new source and update this script's revision, date, and hashes first. No downloaded Lua is executed; only literal tables are parsed. Review the diff and run `tests/run.py`.

Source SHA-256:

- `HDGR_VendorAugment.lua`: `809e6fe4da687db6e5c86f6d544defc44d02dee3c1b48333d7d8fb2343496fbb`
- `LICENSE`: `82525e52ca7130c148e304e06e4a9e1416603c0d10f3d7b7ae2fab804dd2ba2e`
