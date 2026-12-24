# Pitfall II - Lost Caverns - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Pitfall II - Lost Caverns** (Activision / Pony Canyon, 1985) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 9,081 bytes of code and 7,303 of named data; not one byte unassigned.
- **48.9 %** of the instructions commented, 530 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole caverns, in a single picture, and the route of the perfect game: [THE MAP](docs/THE-MAP.md). The 199,000 points, one by one: [THE TREASURES](docs/THE-TREASURES.md).
- The rat you can only catch from one side, the balloon that was a bat and the screen that never goes dark: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Pitfall2-disassembly/>
(in Spanish: <https://antxiko.github.io/Pitfall2-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `pitfall2.rom` (sha1 `78079266...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
