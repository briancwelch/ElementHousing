# ElementHousing artwork

`Icon.tga` is the original custom housing artwork from the ElementHousing updater, resized to 256 x 256 without changing its design. It always identifies the minimap launcher and addon list.

The 16 control glyphs in `Icons` are original ElementHousing artwork. The UI uses nMediaTag glyphs when that optional addon is loaded; otherwise it uses these bundled glyphs. Native decor thumbnails remain supplied by Blizzard.

`VendorPin.tga` is an original 64 x 64 storefront map marker with a cyan-to-purple border, dark navy backing, and pale shop glyph. It identifies vendors on world maps, minimaps, and ElementHousing's neighborhood map, retaining the same artwork with every optional integration. Its editable vector source is `Source/VendorPin.svg`; rebuild it alone with `node tools/build_media.mjs --vendor-pin-only`.

`VendorPin-Emerald.tga`, `VendorPin-Amber.tga`, and `VendorPin-Rose.tga` preserve the same geometry and alpha with distinct color gradients. Matching editable SVGs ship in `Source`. The `--vendor-pin-only` build renders all four vendor styles; users select them in ElvUI's Vendors options, with the original Cyan / purple artwork as the default.

All runtime assets are uncompressed 32-bit TGA files with alpha and power-of-two dimensions. Source artwork is preserved in `Source`. Rebuild with `node tools/build_media.mjs` and the development package `sharp`; neither Node nor sharp is required in WoW.
