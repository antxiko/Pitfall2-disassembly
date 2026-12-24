# Secretos y fallos

## La rata solo se deja por la izquierda

![la rata te empuja](../imagenes/rata_empuja.gif)

Vale 15.000 puntos, el triple que un oro. Si le llegas **por la izquierda**, la coges (0xAB3E). Si le llegas **por la derecha**, corre hacia ti, te empuja y te tira al lago. Hay que dar un rodeo por abajo.

## El globo es un murciélago

En el pozo del centro, el murciélago que vuela dos pisos por encima de ti **se convierte en globo** la siguiente vez que entra (`sera_globo`, 0xA706). Si lo coges, ese murciélago no vuelve mientras no te alejes.

## La pantalla que no se apaga

El juego cuenta el rato que llevas sin tocar nada para apagar la pantalla. Pero un salto mal puesto (0x9BD0) **se cumple siempre**, y jugando no cuenta nunca. Solo funciona en la pausa y en el final.

## Una mancha al pie de las escaleras

![la mancha](../imagenes/pie_de_escalera.png)

Donde una escalera acaba en suelo entero queda **un cuadrito verde y una raya negra**. No es un fallo de nuestro dibujo: el cartucho lo pinta así.

## No hay claves

Ni trucos de teclado, ni textos escondidos. El segundo botón y la tecla HOME se leen, y no hacen nada.

## Restos

- Un quinto dibujo de Harry nadando, que no sale nunca.
- Tres entradas de rutinas a las que no llama nadie.
- Cinco variables que se escriben y nadie lee.

## Los otros volcados

- **Las cintas de Estados Unidos, Reino Unido y España, los discos y otro cartucho**: el mismo juego. Solo cambian los 16 últimos bytes, que no lee nadie. Como todos llevan los mismos menos el de esta web, lo más probable es que los originales sean aquellos. *Es suposición nuestra.*
- **El marcado `[a]` no es este juego**: es el [primer Pitfall!](https://antxiko.github.io/Pitfall-MSX-disassembly/), mal etiquetado.
- **Copias italianas de revista**: Caverns, The Rider, Mickey y Explorer. Les borraron el título y la firma. En Explorer cambiaron además **una celda del mapa**. Y a una de las dos de Mickey le faltan todos los bytes de un mismo valor: así no puede funcionar.

Las copias las hemos comparado, no ejecutado.
