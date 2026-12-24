# The treasures

| | Points |
|---|---|
| What you start with | 4,000 |
| Each piece of gold, and there are 28 | 5,000 |
| The rat | 15,000 |
| Quickclaw | 10,000 |
| Rhonda | 10,000 |
| The diamond | 20,000 |
| **Everything** | **199,000** |

![the gold](imagenes/oro_brilla.gif) ![the rat](imagenes/rata.gif) ![Rhonda](imagenes/rhonda.gif) ![the diamond](imagenes/diamante.gif)

## The perfect game

[![the route](imagenes/mapa_ruta_peq.png)](imagenes/mapa_ruta.png)

*In purple, where Harry goes. Click to follow it up close.*

**199,000 points in 12 minutes and 29 seconds.** He takes everything, nothing touches him and he does not lose a single point. It is played with the keys alone (`tools/partida.py` repeats them). We worked out the route from the map, and a program looked for the steps by trying on a copy of the game.

The order matters:

1. The surface gold and the lakes.
2. The whole right side, downwards.
3. **The balloon shaft, four times**: it is the only way in to the gold in that column.
4. Rhonda, the middle downwards and the jump to the diamond.
5. The whole left side, upwards, and the rat.
6. **Quickclaw, last.** It is right under the start, but taking it with the other two ends the game.

## The jump to the diamond

![the jump to the diamond](imagenes/salta_al_diamante.gif)

Its floor is closed. The only way in is a ledge in a shaft, and **you have to throw yourself from many floors above**. In the air the controls do nothing: Harry keeps going the way he jumped and bounces off the walls.

![from ledge to ledge](imagenes/salta_a_la_otra_repisa.gif)

*The same way of jumping, from one ledge to another.*
