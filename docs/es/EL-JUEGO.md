# El juego

Harry baja a unas cavernas a buscar a su sobrina Rhonda, a Quickclaw y un diamante. Cuando tiene a los tres, se acaba. **No hay vidas ni reloj.**

![los primeros pasos](../imagenes/salida.gif)

*Los nombres no están en el cartucho: son los del juego según [Wikipedia](https://en.wikipedia.org/wiki/Pitfall_II:_Lost_Caverns), en inglés.*

## Los controles

| | |
|---|---|
| Flechas o mando 1 | andar, trepar, nadar |
| Espacio o botón 1 | saltar |
| ESC | pausa |
| RETURN | quitar y poner la música |
| STOP | volver a empezar |

## Saltar

El salto da para un escorpión o para un hueco, **justo**: 26 puntos de largo y 6 de alto.

![saltar los huecos](../imagenes/tres_huecos.gif) ![una escalera larga](../imagenes/escalera_larga.gif)

## El agua

![nadar](../imagenes/olas.gif) ![bucear por el oro](../imagenes/bucea_oro.gif) ![salir del agua](../imagenes/sale_del_agua.gif)

Abajo bucea; si sueltas, sube solo. Se sale nadando contra una orilla.

![la catarata](../imagenes/catarata.gif) ![del primer lago al segundo](../imagenes/al_lago.gif)

La catarata te empuja siempre hacia abajo. Y en el fondo de las cavernas hay un río **sin orillas**: solo se sale por la escalera de la última pantalla de la derecha.

![el río](../imagenes/rio.gif)

## El globo

![coger el globo](../imagenes/globo_coge.gif) ![subir](../imagenes/globo_sube.gif)

En el gran pozo del centro hay un globo. Se coge saltando desde una repisa, y sube solo; apretando arriba, el doble de deprisa. No baja.

![pinchado](../imagenes/globo_pinchado.gif) ![arriba del todo](../imagenes/globo_arriba.gif)

Un murciélago lo puede pinchar. Arriba del todo, se suelta.

## Lo que cuesta morir

![muere](../imagenes/muere.gif)

No pierdes una vida: **pierdes puntos**. Harry vuelve volando hasta la última cruz que tocó (`vuelve_a_la_cruz`, 0xAB8B), y cada cuadro del viaje cuesta 9. Son unos 250 por piso y 1.000 por pantalla: **cuanto más lejos esté la cruz, más caro**.

Vale la última cruz que toques, aunque sea una de antes. La puntuación no baja de cero, y los tesoros no se pierden.

![una caída](../imagenes/caida_100.gif)

Caerse cuesta 100, sean los pisos que sean. En el agua y en el pozo del globo es gratis.

## El final

![el final](../imagenes/quickclaw_y_fiesta.gif)

Harry da 32 saltos y se queda quieto. **No hay ni un letrero.** De ahí solo se sale con STOP.

En otras versiones había más: según Wikipedia, las de Atari 800 y 5200 tenían zonas nuevas después de acabar. **En esta no las hay**: solo existe este mapa.

## La demostración

![la demostración](../imagenes/demostracion.gif)

Si no tocas nada, juega solo. No está grabado: son cuatro reglas, ir a la derecha y poco más (`mandos_de_la_demo`, 0x9BEA). **Muere siempre en el mismo escorpión**, y repite hasta quedarse a cero.
