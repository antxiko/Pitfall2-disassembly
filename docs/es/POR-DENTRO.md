# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `pitfall2.rom` (16.384 bytes, sha1 `78079266711e60420480e4d95a39f0d7d974ad32`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 16.384 |
| de ellos, código | 9.081 |
| y datos, con nombre | 7.303 |
| bytes sin identificar | 0 |
| instrucciones | 4.794 |
| instrucciones comentadas | 2.344 (48,9 %) |
| rutinas y etiquetas | 530 |

Todo está medido en nuestro emulador, no en un MSX.

## Un mapa en 256 bytes

Las cavernas son 32 filas de ocho celdas, **un byte por celda** (`DATA_plano`, 0x9A5C). La mitad del byte dice qué suelo hay, y la otra mitad, qué hay en ella. Con 32 bytes más para las paredes, está todo.

## Una pantalla que corre sin poder

El MSX no sabe correr la pantalla de punto en punto. Este juego sube y baja de dos en dos. Lo consigue teniendo **los mismos dibujos hechos cuatro veces**, cada uno a una altura:

![las cuatro alturas](../imagenes/cuatro_alturas.png)

Para mover la pantalla basta con cambiar de juego de dibujos. Y se pinta en una pantalla mientras se ve la otra.

De lado no corre: cambia de golpe, con un cuadro en negro.

## Lo que comparte con los otros de Activision

Con [Ghostbusters](https://antxiko.github.io/Ghostbusters-disassembly/es/), del mismo adaptador, 339 bytes en trozos idénticos: el logotipo, dar la vuelta a los dibujos, el descompresor y la tabla del mando.

Con el [primer Pitfall!](https://antxiko.github.io/Pitfall-MSX-disassembly/), solo 15. **No es aquel juego ampliado: es otro programa.**

## La memoria

| Zona | Qué hay |
|---|---|
| 0xE000 | qué se está haciendo: jugar, el título, la demostración |
| 0xE003-0xE022 | los cuatro objetos que se ven |
| 0xE047, 0xE0DD | la celda y la posición de Harry |
| 0xE050 | cómo está: cae, salta, nada, trepa, va en globo |
| 0xE058 | los puntos |
| 0xE05E | la última cruz |
| 0xE060-0xE062 | Quickclaw, Rhonda y el diamante |
