# Bundled map libraries

HereBeDragons and HereBeDragons-Pins by Nevcairiel provide map projection and world-map/minimap pin placement. Bundled unmodified from the official [2.18-release](https://github.com/Nevcairiel/HereBeDragons/tree/90a7b2d8c065010dfb866e2b6bd56f5bc930029b), commit `90a7b2d8c065010dfb866e2b6bd56f5bc930029b`, retrieved 2026-10-19. Existing LibStub and CallbackHandler are reused. LibStub selects the newest compatible loaded copy when another addon also embeds these libraries.

The project's [BSD license](https://www.curseforge.com/wow/addons/herebedragons/license) is reproduced in `LICENSE-HereBeDragons.txt`; its published notice uses placeholder copyright fields, retained verbatim there.

- `HereBeDragons-2.0.lua`: SHA-256 `285d448a5b6108fe20d13e8fcf4f271f3ba55a56ac1a120639ffa9b5fa0a2df1`
- `HereBeDragons-Pins-2.0.lua`: SHA-256 `9008cc5787d63acecc4855b0fb2eb6e5278ced13293334a4aa48498b44ae87cd`

Offline tests compile these files and check the pinned hashes. Addon behavior tests exercise their public API contract in place of Blizzard's renderer; actual projection and minimap positioning still require the WoW client.
