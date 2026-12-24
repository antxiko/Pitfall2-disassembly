# Secrets and bugs

## The rat can only be had from the left

![the rat pushes you](imagenes/rata_empuja.gif)

It is worth 15,000 points, three times a piece of gold. Reach it **from the left** and you catch it (0xAB3E). Reach it **from the right** and it runs at you, pushes you and throws you in the lake. You have to go round from below.

## The balloon is a bat

In the shaft in the middle, the bat flying two floors above you **turns into a balloon** the next time it comes in (`sera_globo`, 0xA706). If you catch it, that bat does not come back until you go away.

## The screen that never goes dark

The game counts how long you have not touched anything so as to switch the screen off. But a misplaced jump (0x9BD0) **always goes through**, and in play it never counts. It only works in the pause and at the ending.

## A smudge at the foot of the ladders

![the smudge](imagenes/pie_de_escalera.png)

Where a ladder ends on solid ground there is **a little green square and a black line**. It is not a mistake in our drawing: the cartridge paints it like that.

## There are no codes

No keyboard tricks and no hidden texts. The second button and the HOME key are read, and do nothing.

## Leftovers

- A fifth drawing of Harry swimming, which never shows.
- Three entries to routines that nothing calls.
- Five variables that are written and nothing reads.

## The other dumps

- **The tapes from the United States, the United Kingdom and Spain, the floppies and another cartridge**: the same game. Only the last 16 bytes change, and nothing reads them. As they all carry the same ones except the dump on this site, most likely theirs are the originals. *That is our guess.*
- **The one marked `[a]` is not this game**: it is the [first Pitfall!](https://antxiko.github.io/Pitfall-MSX-disassembly/), mislabelled.
- **Italian magazine copies**: Caverns, The Rider, Mickey and Explorer. The title and the signature were erased. In Explorer they also changed **one square of the map**. And one of the two Mickey copies is missing every byte of one value: it cannot work like that.

We compared the copies, we did not run them.
