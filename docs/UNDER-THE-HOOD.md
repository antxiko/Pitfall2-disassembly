# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `pitfall2.rom` (16,384 bytes, sha1 `78079266711e60420480e4d95a39f0d7d974ad32`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte for byte rebuild and checks
    make test         # the tests (the ones on the game need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

The listing, the names and the comments are in Spanish.

## The figures

| | |
|---|---|
| bytes in the cartridge | 16,384 |
| of which, code | 9,081 |
| and data, named | 7,303 |
| unidentified bytes | 0 |
| instructions | 4,794 |
| commented instructions | 2,344 (48.9%) |
| routines and labels | 530 |

Everything is measured on our emulator, not on an MSX.

## A map in 256 bytes

The caverns are 32 rows of eight squares, **one byte per square** (`DATA_plano`, 0x9A5C). Half the byte says what floor there is, and the other half, what is on it. With 32 more bytes for the walls, that is all.

## A screen that scrolls when it cannot

The MSX does not know how to scroll the screen pixel by pixel. This game goes up and down two at a time. It manages by having **the same drawings made four times**, each at a different height:

![the four heights](imagenes/cuatro_alturas.png)

To move the screen it is enough to change the set of drawings. And it paints on one screen while the other is showing.

Sideways it does not scroll: it changes all at once, with one black frame.

## What it shares with the other Activision ones

With [Ghostbusters](https://antxiko.github.io/Ghostbusters-disassembly/), by the same adapter, 339 bytes in identical pieces: the logo, turning the drawings round, the unpacker and the joystick table.

With the [first Pitfall!](https://antxiko.github.io/Pitfall-MSX-disassembly/), only 15. **It is not that game made bigger: it is another program.**

## The memory

| Zone | What is there |
|---|---|
| 0xE000 | what is going on: playing, the title, the demo |
| 0xE003-0xE022 | the four objects on view |
| 0xE047, 0xE0DD | Harry's square and position |
| 0xE050 | what he is doing: falling, jumping, swimming, climbing, on the balloon |
| 0xE058 | the score |
| 0xE05E | the last cross |
| 0xE060-0xE062 | Quickclaw, Rhonda and the diamond |
