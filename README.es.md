# Pitfall II - Lost Caverns - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Pitfall II - Lost Caverns** (Activision / Pony Canyon, 1985) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 9.081 bytes de código y 7.303 de datos con nombre; ni un byte sin asignar.
- **48,9 %** de las instrucciones comentadas, 530 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las cavernas enteras, en una sola imagen, y la ruta de la partida perfecta: [EL MAPA](docs/es/EL-MAPA.md). Los 199.000 puntos, uno a uno: [LOS TESOROS](docs/es/LOS-TESOROS.md).
- La rata que solo se deja coger por un lado, el globo que era un murciélago y la pantalla que no se apaga: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Pitfall2-disassembly/es/>
(en inglés: <https://antxiko.github.io/Pitfall2-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `pitfall2.rom` (sha1 `78079266...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
