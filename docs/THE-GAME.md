# The game

Harry goes down into some caverns to look for his niece Rhonda, for Quickclaw and for a diamond. When he has all three, it is over. **There are no lives and no clock.**

![the first steps](imagenes/salida.gif)

*The names are not in the cartridge: they are the game's, according to [Wikipedia](https://en.wikipedia.org/wiki/Pitfall_II:_Lost_Caverns).*

## The controls

| | |
|---|---|
| Arrows or joystick 1 | walk, climb, swim |
| Space or button 1 | jump |
| ESC | pause |
| RETURN | music off and on |
| STOP | start again |

## Jumping

The jump is enough for a scorpion or a gap, **just about**: 26 pixels long and 6 high.

![jumping the gaps](imagenes/tres_huecos.gif) ![a long ladder](imagenes/escalera_larga.gif)

## The water

![swimming](imagenes/olas.gif) ![diving for the gold](imagenes/bucea_oro.gif) ![getting out](imagenes/sale_del_agua.gif)

Down dives; let go and he comes up by himself. You get out by swimming against a bank.

![the waterfall](imagenes/catarata.gif) ![from the first lake to the second](imagenes/al_lago.gif)

The waterfall always pushes you down. And at the bottom of the caverns there is a river **with no banks**: the only way out is the ladder on the last screen to the right.

![the river](imagenes/rio.gif)

## The balloon

![catching the balloon](imagenes/globo_coge.gif) ![going up](imagenes/globo_sube.gif)

In the great shaft in the middle there is a balloon. You catch it by jumping from a ledge, and it rises by itself; hold up and it goes twice as fast. It does not come down.

![burst](imagenes/globo_pinchado.gif) ![at the very top](imagenes/globo_arriba.gif)

A bat can burst it. At the very top, he lets go.

## What dying costs

![dying](imagenes/muere.gif)

You do not lose a life: **you lose points**. Harry flies back to the last cross he touched (`vuelve_a_la_cruz`, 0xAB8B), and each frame of the trip costs 9. That is some 250 per floor and 1,000 per screen: **the further the cross, the dearer**.

The last cross you touch counts, even if it is an earlier one. The score does not go below zero, and treasures are not lost.

![a fall](imagenes/caida_100.gif)

Falling costs 100, however many floors it is. In the water and in the balloon shaft it is free.

## The ending

![the ending](imagenes/quickclaw_y_fiesta.gif)

Harry jumps 32 times and stands still. **There is not a single word.** The only way out is STOP.

Other versions had more: according to Wikipedia, the Atari 800 and 5200 ones had new areas after finishing. **There are none in this one**: this is the only map.

## The demo

![the demo](imagenes/demostracion.gif)

If you touch nothing, it plays by itself. It is not recorded: it is four rules, going right and little else (`mandos_de_la_demo`, 0x9BEA). **It always dies on the same scorpion**, and goes on until it is down to zero.
