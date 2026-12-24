# Los tesoros

| | Puntos |
|---|---|
| Lo que tienes al empezar | 4.000 |
| Cada oro, y hay 28 | 5.000 |
| La rata | 15.000 |
| Quickclaw | 10.000 |
| Rhonda | 10.000 |
| El diamante | 20.000 |
| **Todo** | **199.000** |

![el oro](../imagenes/oro_brilla.gif) ![la rata](../imagenes/rata.gif) ![Rhonda](../imagenes/rhonda.gif) ![el diamante](../imagenes/diamante.gif)

## La partida perfecta

[![la ruta](../imagenes/mapa_ruta_peq.png)](../imagenes/mapa_ruta.png)

*En morado, por donde pasa Harry. Pulsa para seguirla de cerca.*

**199.000 puntos en 12 minutos y 29 segundos.** Lo coge todo, no le toca nada y no pierde ni un punto. Está jugada solo con las teclas (`tools/partida.py` las repite). La ruta la pensamos mirando el mapa, y los pasos los buscó un programa probando en una copia del juego.

El orden importa:

1. El oro de la superficie y los lagos.
2. Todo el lado derecho, hacia abajo.
3. **El pozo del globo, cuatro veces**: a los oros de esa columna solo se entra por ahí.
4. Rhonda, el centro hacia abajo y el salto al diamante.
5. El lado izquierdo entero, hacia arriba, y la rata.
6. **Quickclaw, el último.** Está justo debajo de la salida, pero cogerlo con los otros dos acaba el juego.

## El salto al diamante

![el salto al diamante](../imagenes/salta_al_diamante.gif)

Su piso está cerrado. La única entrada es una repisa en un pozo, y **hay que tirarse desde muchos pisos más arriba**. En el aire los mandos no valen: Harry sigue hacia el lado del que saltó y rebota en las paredes.

![de repisa a repisa](../imagenes/salta_a_la_otra_repisa.gif)

*La misma manera de saltar, de una repisa a otra.*
