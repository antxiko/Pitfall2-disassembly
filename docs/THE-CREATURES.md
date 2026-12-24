# The creatures

**They all kill on touch**, and none can be killed. The collision is decided by the video chip itself: only the pixels that are drawn count.

## The bat

![the bat's drawings](imagenes/murcielago.png)

![on the surface](imagenes/murcielago_superficie.gif) ![in the caves](imagenes/murcielago_cueva.gif)

It always goes **from left to right**, up and down (`murcielago`, 0xA687). When it leaves on the right it takes a moment and comes in again.

## The condor

![the condor's drawings](imagenes/condor.png)

![the condor](imagenes/condor.gif)

It goes back and forth, twice as high as the bat (`condor`, 0xA76D). The first time, it comes in from the right.

## The scorpion

![the scorpion's drawings](imagenes/escorpion.png)

![the scorpion](imagenes/escorpion.gif) ![a condor and a scorpion](imagenes/condor_y_escorpion.gif)

It walks along the ground, slowly. **If you are on its floor, it comes for you** (`escorpion`, 0xA7E9). While you jump it does not turn round.

## The frog

![the frog's drawings](imagenes/rana.png)

![the frog](imagenes/rana_escalera.gif)

It jumps from one side to the other of a ladder hole (`rana`, 0xA84B). You cannot jump over it: you have to get onto the ladder, wait for it to change sides and come out on the other.

## The eel

![the eel's drawings](imagenes/anguila.png)

![the eel](imagenes/anguila.gif)

It crosses the water slowly, flickering between white and black (`anguila`, 0xA9FF).
